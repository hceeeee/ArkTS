const express = require('express');
const cors = require('cors');
const path = require('path');
const sqlite3 = require('sqlite3').verbose();
const { v4: uuidv4 } = require('uuid');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const fs = require('fs');

const app = express();
const PORT = 3000;

// 中间件配置
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

// 确保上传目录存在
const uploadDir = path.join(__dirname, '../uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// 初始化数据库
const dbPath = path.join(__dirname, '../data/shijitong.db');
const db = new sqlite3.Database(dbPath);

// 封装数据库操作为Promise
const dbRun = (sql, params = []) => {
  return new Promise((resolve, reject) => {
    db.run(sql, params, function(err) {
      if (err) reject(err);
      else resolve({ lastID: this.lastID, changes: this.changes });
    });
  });
};

const dbGet = (sql, params = []) => {
  return new Promise((resolve, reject) => {
    db.get(sql, params, (err, row) => {
      if (err) reject(err);
      else resolve(row);
    });
  });
};

const dbAll = (sql, params = []) => {
  return new Promise((resolve, reject) => {
    db.all(sql, params, (err, rows) => {
      if (err) reject(err);
      else resolve(rows);
    });
  });
};

// 创建表
db.serialize(() => {
  db.run(`CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    phone TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    avatar TEXT DEFAULT '',
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
  )`);

  db.run(`CREATE TABLE IF NOT EXISTS notes (
    id TEXT PRIMARY KEY,
    userId TEXT NOT NULL,
    title TEXT NOT NULL,
    content TEXT DEFAULT '',
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (userId) REFERENCES users(id)
  )`);

  db.run(`CREATE TABLE IF NOT EXISTS todos (
    id TEXT PRIMARY KEY,
    userId TEXT NOT NULL,
    content TEXT NOT NULL,
    completed INTEGER DEFAULT 0,
    priority TEXT DEFAULT 'medium',
    dueDate DATETIME,
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (userId) REFERENCES users(id)
  )`);

  db.run(`CREATE TABLE IF NOT EXISTS configs (
    key TEXT PRIMARY KEY,
    value TEXT
  )`);
});

// 初始化配置数据
const initConfigs = async () => {
  try {
    const splashImage = await dbGet('SELECT * FROM configs WHERE key = ?', ['splashImage']);
    if (!splashImage) {
      await dbRun('INSERT INTO configs (key, value) VALUES (?, ?)', ['splashImage', JSON.stringify({
        imageUrl: '/uploads/splash.png'
      })]);
    }

    const guideImages = await dbGet('SELECT * FROM configs WHERE key = ?', ['guideImages']);
    if (!guideImages) {
      await dbRun('INSERT INTO configs (key, value) VALUES (?, ?)', ['guideImages', JSON.stringify({
        images: ['/uploads/guide1.png', '/uploads/guide2.png', '/uploads/guide3.png']
      })]);
    }

    const privacy = await dbGet('SELECT * FROM configs WHERE key = ?', ['privacy']);
    if (!privacy) {
      await dbRun('INSERT INTO configs (key, value) VALUES (?, ?)', ['privacy', JSON.stringify({
        content: `《事记通》隐私政策

更新日期：2024年1月1日
生效日期：2024年1月1日

一、我们如何收集和使用您的个人信息
1. 注册信息：用户名、手机号用于账户创建和登录验证
2. 笔记数据：您创建的笔记内容将存储在我们的服务器
3. 待办数据：您创建的待办事项将存储在我们的服务器

二、我们如何保护您的个人信息
1. 我们采用安全的数据传输协议
2. 您的密码将被安全存储
3. 我们不会向第三方分享您的个人数据

三、您的权利
1. 您可以随时查看、修改您的个人信息
2. 您可以随时删除您的笔记和待办数据
3. 您可以注销账户

四、联系我们
如有任何问题，请联系：support@shijitong.com`
      })]);
    }
    console.log('配置数据初始化完成');
  } catch (error) {
    console.error('Init configs error:', error);
  }
};

setTimeout(initConfigs, 1000);

// JWT 密钥
const JWT_SECRET = 'shijitong_secret_key_2024';

// 认证中间件
const authMiddleware = (req, res, next) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) {
    return res.status(401).json({ success: false, message: '未登录' });
  }
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.userId = decoded.userId;
    next();
  } catch (error) {
    return res.status(401).json({ success: false, message: 'Token无效' });
  }
};

// ==================== 闪屏页接口 ====================
app.get('/api/splash/image', async (req, res) => {
  try {
    const config = await dbGet('SELECT value FROM configs WHERE key = ?', ['splashImage']);
    const data = config ? JSON.parse(config.value) : { imageUrl: '' };
    res.json({ success: true, data });
  } catch (error) {
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// ==================== 引导页接口 ====================
app.get('/api/guide/images', async (req, res) => {
  try {
    const config = await dbGet('SELECT value FROM configs WHERE key = ?', ['guideImages']);
    const data = config ? JSON.parse(config.value) : { images: [] };
    res.json({ success: true, data });
  } catch (error) {
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// ==================== 隐私政策接口 ====================
app.get('/api/privacy', async (req, res) => {
  try {
    const config = await dbGet('SELECT value FROM configs WHERE key = ?', ['privacy']);
    const data = config ? JSON.parse(config.value) : { content: '' };
    res.json({ success: true, data });
  } catch (error) {
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// ==================== 认证接口 ====================
// 注册
app.post('/api/auth/register', async (req, res) => {
  try {
    const { username, phone, password } = req.body;
    
    if (!username || !phone || !password) {
      return res.status(400).json({ success: false, message: '请填写完整信息' });
    }

    const existingUser = await dbGet('SELECT * FROM users WHERE username = ? OR phone = ?', [username, phone]);
    if (existingUser) {
      return res.status(400).json({ success: false, message: '用户名或手机号已存在' });
    }

    const id = uuidv4();
    const now = new Date().toISOString();
    
    await dbRun('INSERT INTO users (id, username, phone, password, createdAt, updatedAt) VALUES (?, ?, ?, ?, ?, ?)',
      [id, username, phone, password, now, now]);

    const token = jwt.sign({ userId: id }, JWT_SECRET, { expiresIn: '7d' });
    
    res.json({
      success: true,
      data: {
        token,
        userInfo: { id, username, phone, avatar: '' }
      }
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 登录
app.post('/api/auth/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    
    if (!username || !password) {
      return res.status(400).json({ success: false, message: '请填写用户名和密码' });
    }

    const user = await dbGet('SELECT * FROM users WHERE (username = ? OR phone = ?) AND password = ?',
      [username, username, password]);
    
    if (!user) {
      return res.status(400).json({ success: false, message: '用户名或密码错误' });
    }

    const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });
    
    res.json({
      success: true,
      data: {
        token,
        userInfo: {
          id: user.id,
          username: user.username,
          phone: user.phone,
          avatar: user.avatar
        }
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 重置密码
app.post('/api/auth/reset-password', async (req, res) => {
  try {
    const { phone, code, newPassword } = req.body;
    
    if (code !== '123456') {
      return res.status(400).json({ success: false, message: '验证码错误' });
    }

    const user = await dbGet('SELECT * FROM users WHERE phone = ?', [phone]);
    if (!user) {
      return res.status(400).json({ success: false, message: '手机号未注册' });
    }

    const now = new Date().toISOString();
    await dbRun('UPDATE users SET password = ?, updatedAt = ? WHERE phone = ?', [newPassword, now, phone]);
    
    res.json({ success: true, message: '密码重置成功' });
  } catch (error) {
    console.error('Reset password error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 退出登录
app.post('/api/auth/logout', authMiddleware, (req, res) => {
  res.json({ success: true, message: '退出成功' });
});

// ==================== 用户接口 ====================
// 获取用户信息
app.get('/api/user/info', authMiddleware, async (req, res) => {
  try {
    const user = await dbGet('SELECT id, username, phone, avatar FROM users WHERE id = ?', [req.userId]);
    if (!user) {
      return res.status(404).json({ success: false, message: '用户不存在' });
    }
    res.json({ success: true, data: user });
  } catch (error) {
    console.error('Get user info error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 更新头像
const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => cb(null, `avatar_${req.userId}_${Date.now()}${path.extname(file.originalname)}`)
});
const upload = multer({ storage });

app.put('/api/user/avatar', authMiddleware, async (req, res) => {
  try {
    if (req.is('application/json') && req.body && req.body.avatar) {
      const base64Data = req.body.avatar;
      const matches = base64Data.match(/^data:image\/(\w+);base64,(.+)$/);
      
      if (!matches) {
        return res.status(400).json({ success: false, message: '无效的图片格式' });
      }
      
      const ext = matches[1];
      const data = matches[2];
      const buffer = Buffer.from(data, 'base64');
      const filename = `avatar_${req.userId}_${Date.now()}.${ext}`;
      const filepath = path.join(uploadDir, filename);
      
      fs.writeFileSync(filepath, buffer);
      
      const avatarUrl = `/uploads/${filename}`;
      const now = new Date().toISOString();
      await dbRun('UPDATE users SET avatar = ?, updatedAt = ? WHERE id = ?', [avatarUrl, now, req.userId]);
      
      return res.json({ success: true, data: { avatar: avatarUrl } });
    }
    
    upload.single('avatar')(req, res, async (err) => {
      if (err) {
        return res.status(400).json({ success: false, message: '上传失败' });
      }
      
      if (!req.file) {
        return res.status(400).json({ success: false, message: '请选择图片' });
      }
      
      const avatarUrl = `/uploads/${req.file.filename}`;
      const now = new Date().toISOString();
      await dbRun('UPDATE users SET avatar = ?, updatedAt = ? WHERE id = ?', [avatarUrl, now, req.userId]);
      
      res.json({ success: true, data: { avatar: avatarUrl } });
    });
  } catch (error) {
    console.error('Update avatar error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 修改密码
app.put('/api/user/password', authMiddleware, async (req, res) => {
  try {
    const { oldPassword, newPassword } = req.body;
    
    const user = await dbGet('SELECT * FROM users WHERE id = ?', [req.userId]);
    if (user.password !== oldPassword) {
      return res.status(400).json({ success: false, message: '原密码错误' });
    }
    
    const now = new Date().toISOString();
    await dbRun('UPDATE users SET password = ?, updatedAt = ? WHERE id = ?', [newPassword, now, req.userId]);
    
    res.json({ success: true, message: '密码修改成功' });
  } catch (error) {
    console.error('Change password error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// ==================== 笔记接口 ====================
// 获取笔记列表
app.get('/api/notes', authMiddleware, async (req, res) => {
  try {
    const notes = await dbAll('SELECT * FROM notes WHERE userId = ? ORDER BY updatedAt DESC', [req.userId]);
    res.json({ success: true, data: notes });
  } catch (error) {
    console.error('Get notes error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 搜索笔记
app.get('/api/notes/search', authMiddleware, async (req, res) => {
  try {
    const { q } = req.query;
    const notes = await dbAll('SELECT * FROM notes WHERE userId = ? AND (title LIKE ? OR content LIKE ?) ORDER BY updatedAt DESC',
      [req.userId, `%${q}%`, `%${q}%`]);
    res.json({ success: true, data: notes });
  } catch (error) {
    console.error('Search notes error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 创建笔记
app.post('/api/notes', authMiddleware, async (req, res) => {
  try {
    const { title, content } = req.body;
    const id = uuidv4();
    const now = new Date().toISOString();
    
    await dbRun('INSERT INTO notes (id, userId, title, content, createdAt, updatedAt) VALUES (?, ?, ?, ?, ?, ?)',
      [id, req.userId, title || '无标题', content || '', now, now]);
    
    const note = await dbGet('SELECT * FROM notes WHERE id = ?', [id]);
    res.json({ success: true, data: note });
  } catch (error) {
    console.error('Create note error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 更新笔记
app.put('/api/notes/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { title, content } = req.body;
    const now = new Date().toISOString();
    
    await dbRun('UPDATE notes SET title = ?, content = ?, updatedAt = ? WHERE id = ? AND userId = ?',
      [title, content, now, id, req.userId]);
    
    const note = await dbGet('SELECT * FROM notes WHERE id = ?', [id]);
    res.json({ success: true, data: note });
  } catch (error) {
    console.error('Update note error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 删除笔记
app.delete('/api/notes/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await dbRun('DELETE FROM notes WHERE id = ? AND userId = ?', [id, req.userId]);
    res.json({ success: true, message: '删除成功' });
  } catch (error) {
    console.error('Delete note error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// ==================== 待办接口 ====================
// 获取待办列表
app.get('/api/todos', authMiddleware, async (req, res) => {
  try {
    const todos = await dbAll('SELECT * FROM todos WHERE userId = ? ORDER BY createdAt DESC', [req.userId]);
    res.json({ success: true, data: todos });
  } catch (error) {
    console.error('Get todos error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 创建待办
app.post('/api/todos', authMiddleware, async (req, res) => {
  try {
    const { content, priority, dueDate } = req.body;
    const id = uuidv4();
    const now = new Date().toISOString();
    
    await dbRun('INSERT INTO todos (id, userId, content, priority, dueDate, createdAt, updatedAt) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [id, req.userId, content, priority || 'medium', dueDate || null, now, now]);
    
    const todo = await dbGet('SELECT * FROM todos WHERE id = ?', [id]);
    res.json({ success: true, data: todo });
  } catch (error) {
    console.error('Create todo error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 更新待办
app.put('/api/todos/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { content, priority, dueDate, completed } = req.body;
    const now = new Date().toISOString();
    
    await dbRun('UPDATE todos SET content = ?, priority = ?, dueDate = ?, completed = ?, updatedAt = ? WHERE id = ? AND userId = ?',
      [content, priority, dueDate, completed ? 1 : 0, now, id, req.userId]);
    
    const todo = await dbGet('SELECT * FROM todos WHERE id = ?', [id]);
    res.json({ success: true, data: todo });
  } catch (error) {
    console.error('Update todo error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 切换待办状态
app.put('/api/todos/:id/toggle', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const now = new Date().toISOString();
    
    const todo = await dbGet('SELECT * FROM todos WHERE id = ? AND userId = ?', [id, req.userId]);
    if (!todo) {
      return res.status(404).json({ success: false, message: '待办不存在' });
    }
    
    const newCompleted = todo.completed ? 0 : 1;
    await dbRun('UPDATE todos SET completed = ?, updatedAt = ? WHERE id = ?', [newCompleted, now, id]);
    
    const updatedTodo = await dbGet('SELECT * FROM todos WHERE id = ?', [id]);
    res.json({ success: true, data: updatedTodo });
  } catch (error) {
    console.error('Toggle todo error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 删除待办
app.delete('/api/todos/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await dbRun('DELETE FROM todos WHERE id = ? AND userId = ?', [id, req.userId]);
    res.json({ success: true, message: '删除成功' });
  } catch (error) {
    console.error('Delete todo error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// ==================== 首页概览接口 ====================
app.get('/api/home/overview', authMiddleware, async (req, res) => {
  try {
    const todayTodos = await dbAll(`
      SELECT id, content, completed, priority, dueDate, createdAt 
      FROM todos 
      WHERE userId = ? AND completed = 0
      ORDER BY 
        CASE priority 
          WHEN 'high' THEN 1 
          WHEN 'medium' THEN 2 
          WHEN 'low' THEN 3 
        END,
        createdAt DESC
      LIMIT 5
    `, [req.userId]);
    
    const recentNotes = await dbAll(`
      SELECT id, title, content, updatedAt 
      FROM notes 
      WHERE userId = ?
      ORDER BY updatedAt DESC
      LIMIT 5
    `, [req.userId]);
    
    res.json({
      success: true,
      data: { todayTodos, recentNotes }
    });
  } catch (error) {
    console.error('Get overview error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

// 错误处理
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ success: false, message: '服务器错误' });
});

// 启动服务器
app.listen(PORT, '0.0.0.0', () => {
  console.log(`事记通服务器运行在 http://0.0.0.0:${PORT}`);
});
