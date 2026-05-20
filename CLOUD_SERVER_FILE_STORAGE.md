# 云服务器文件存储部署指南

## 📋 需求背景

**问题**: 
- Microsoft Office Online Viewer 需要公网可访问的文件URL
- 当前文件存储在浏览器IndexedDB中(本地Blob URL)
- Blob URL无法被微软服务访问

**解决方案**:
- 在云服务器上搭建文件存储服务
- 上传文件后获取公网HTTPS URL
- 将URL传递给Office Online Viewer进行预览

---

## 🎯 方案选择

### 方案对比

| 方案 | 难度 | 成本 | 维护 | 推荐度 |
|------|------|------|------|--------|
| **1Panel + Nginx静态文件服务** | ⭐⭐ | 低(已有服务器) | 简单 | ✅✅✅✅✅ |
| 阿里云OSS | ⭐ | 中(按量付费) | 无需维护 | ✅✅✅✅ |
| 腾讯云COS | ⭐ | 中(按量付费) | 无需维护 | ✅✅✅✅ |
| MinIO自建对象存储 | ⭐⭐⭐ | 低 | 较复杂 | ✅✅✅ |
| Nextcloud私有云盘 | ⭐⭐⭐⭐ | 低 | 复杂 | ✅✅ |

**推荐**: 使用1Panel + Nginx静态文件服务(最简单,利用现有资源)

---

## 🔧 方案一: 1Panel + Nginx静态文件服务(推荐)

### 步骤1: 创建文件存储目录

通过1Panel面板或SSH连接服务器:

```bash
# SSH登录服务器
ssh root@your-server-ip

# 创建文件存储目录
mkdir -p /opt/files/uploads
chmod 755 /opt/files/uploads

# 创建日志目录
mkdir -p /opt/files/logs
```

---

### 步骤2: 配置Nginx静态文件服务

#### 方法A: 通过1Panel面板配置

1. 登录1Panel面板
2. 进入"网站" → "创建网站"
3. 选择"静态网站"
4. 配置:
   - **域名**: `files.yourdomain.com` (或使用IP)
   - **根目录**: `/opt/files/uploads`
   - **PHP版本**: 不需要
   - **SSL证书**: 申请Let's Encrypt免费证书(必须HTTPS)

5. 点击"创建"

#### 方法B: 手动配置OpenResty

如果1Panel不支持,手动创建OpenResty配置文件:

```bash
# OpenResty配置文件通常在这些位置之一:
# /usr/local/openresty/nginx/conf/conf.d/
# /etc/openresty/conf.d/
# /opt/1panel/apps/openresty/openresty/www/sites/

# 找到你的OpenResty配置目录
sudo find / -name "openresty" -type d 2>/dev/null | grep conf

# 创建配置文件(以常见路径为例)
sudo nano /usr/local/openresty/nginx/conf/conf.d/files.conf
```

**配置文件内容**:
```nginx
server {
    listen 80;
    server_name 120.48.138.245;  # 直接使用IP,不要加http://
    
    # 强制HTTPS (如果已配置SSL)
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name 120.48.138.245;  # 直接使用IP,不要加http://
    
    # SSL证书配置
    # 注意: IP地址无法申请Let's Encrypt证书,需要使用自签名证书或购买商业证书
    ssl_certificate /path/to/your/cert.pem;      # 替换为实际证书路径
    ssl_certificate_key /path/to/your/key.pem;   # 替换为实际私钥路径
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    
    # 文件存储根目录
    root /opt/1panel/www/sites/uploads/index/files;
    
    # 允许跨域访问(CORS)
    location / {
        add_header Access-Control-Allow-Origin *;
        add_header Access-Control-Allow-Methods 'GET, HEAD, OPTIONS';
        add_header Access-Control-Allow-Headers 'DNT,X-Mx-ReqToken,Keep-Alive,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type';
        
        if ($request_method = 'OPTIONS') {
            return 204;
        }
        
        # 启用目录浏览(可选,方便调试)
        autoindex on;
        autoindex_exact_size off;
        autoindex_localtime on;
        
        # 设置文件缓存
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
    
    # 日志配置
    access_log /opt/files/logs/access.log;
    error_log /opt/files/logs/error.log;
    
    # 限制上传文件大小(如果需要上传功能)
    client_max_body_size 100M;
}
```

**测试并重启OpenResty**:
```bash
# 测试配置是否正确
sudo /usr/local/openresty/bin/openresty -t

# 重启OpenResty
sudo systemctl restart openresty
# 或者
sudo /usr/local/openresty/bin/openresty -s reload
```

---

### 步骤3: 申请SSL证书(必须HTTPS)

#### 方法A: 通过1Panel自动申请

1. 在1Panel网站配置中
2. 点击"SSL"标签
3. 选择"Let's Encrypt"
4. 点击"申请证书"
5. 等待自动完成

#### 方法B: 手动使用Certbot

```bash
# 安装Certbot
sudo apt update
sudo apt install certbot python3-certbot-nginx

# 申请证书
sudo certbot --nginx -d files.yourdomain.com

# 自动续期
sudo crontab -e
# 添加以下行(每天凌晨2点检查续期)
0 2 * * * /usr/bin/certbot renew --quiet
```

---

### 步骤4: 测试文件访问

上传一个测试文件:

```bash
# 上传测试文件
echo "Hello World" > /opt/files/uploads/test.txt

# 浏览器访问
https://files.yourdomain.com/test.txt
```

**预期结果**:
- ✅ 浏览器显示"Hello World"
- ✅ HTTPS锁图标显示正常
- ✅ 无CORS错误

---

### 步骤5: 集成到前端代码

修改FileUpload组件,上传文件到服务器:

#### 5.1 创建上传API

**后端接口**(可以使用Node.js/Python/PHP等):

**Node.js示例** (`upload-server.js`):
```javascript
const express = require('express');
const multer = require('multer');
const cors = require('cors');
const path = require('path');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = 3001;

// 允许跨域
app.use(cors());

// 配置文件存储
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, '/opt/files/uploads');
  },
  filename: function (req, file, cb) {
    // 生成唯一文件名,保留扩展名
    const ext = path.extname(file.originalname);
    const uniqueName = `${uuidv4()}${ext}`;
    cb(null, uniqueName);
  }
});

const upload = multer({ 
  storage: storage,
  limits: { fileSize: 100 * 1024 * 1024 } // 100MB限制
});

// 上传接口
app.post('/api/upload', upload.single('file'), (req, res) => {
  if (!req.file) {
    return res.status(400).json({ error: '没有文件上传' });
  }
  
  // 返回公网URL
  const fileUrl = `https://files.yourdomain.com/${req.file.filename}`;
  
  res.json({
    success: true,
    fileId: req.file.filename,
    fileName: req.file.originalname,
    fileSize: req.file.size,
    fileUrl: fileUrl,
    uploadedAt: new Date().toISOString()
  });
});

// 删除接口
app.delete('/api/upload/:fileId', (req, res) => {
  const fs = require('fs');
  const filePath = `/opt/files/uploads/${req.params.fileId}`;
  
  if (fs.existsSync(filePath)) {
    fs.unlinkSync(filePath);
    res.json({ success: true, message: '文件已删除' });
  } else {
    res.status(404).json({ error: '文件不存在' });
  }
});

app.listen(PORT, () => {
  console.log(`文件上传服务运行在 http://localhost:${PORT}`);
});
```

**安装依赖**:
```bash
npm init -y
npm install express multer cors uuid
```

**启动服务**:
```bash
node upload-server.js
```

**使用PM2保持后台运行**:
```bash
npm install -g pm2
pm2 start upload-server.js --name "file-upload"
pm2 save
pm2 startup
```

---

#### 5.2 修改前端FileUpload组件

**文件**: `src/components/FileUpload.tsx`

```typescript
import { useState, useCallback } from 'react'
import { Upload, Button, message, Progress } from 'antd'
import { UploadOutlined, CloseOutlined } from '@ant-design/icons'
import type { UploadFile, UploadProps } from 'antd'
import axios from 'axios'

interface FileUploadProps {
  accept?: string
  maxSize?: number // MB
  multiple?: boolean
  onSuccess?: (files: Array<{ id: string; name: string; size: number; url: string }>) => void
}

// 云服务器地址
const UPLOAD_SERVER_URL = 'https://files.yourdomain.com/api/upload'

const FileUpload: React.FC<FileUploadProps> = ({
  accept,
  maxSize = 100,
  multiple = false,
  onSuccess,
}) => {
  const [fileList, setFileList] = useState<UploadFile[]>([])
  const [uploading, setUploading] = useState(false)
  const [progress, setProgress] = useState(0)

  const handleUpload = useCallback(async () => {
    if (fileList.length === 0) {
      message.warning('请先选择文件')
      return
    }

    setUploading(true)
    setProgress(0)

    try {
      const uploadedFiles: Array<{ id: string; name: string; size: number; url: string }> = []
      
      // 逐个上传文件
      for (let i = 0; i < fileList.length; i++) {
        const file = fileList[i]
        const actualFile = file.originFileObj as File
        
        if (!actualFile) {
          message.error(`文件 ${file.name} 无效`)
          continue
        }

        // 创建FormData
        const formData = new FormData()
        formData.append('file', actualFile)

        // 上传到服务器
        const response = await axios.post(UPLOAD_SERVER_URL, formData, {
          headers: {
            'Content-Type': 'multipart/form-data',
          },
          onUploadProgress: (progressEvent) => {
            const percentCompleted = Math.round(
              ((i + progressEvent.loaded / progressEvent.total!) / fileList.length) * 100
            )
            setProgress(percentCompleted)
          },
        })

        if (response.data.success) {
          uploadedFiles.push({
            id: response.data.fileId,
            name: response.data.fileName,
            size: response.data.fileSize,
            url: response.data.fileUrl,  // ← 公网URL
          })
        }
      }

      message.success(`${uploadedFiles.length} 个文件上传成功`)
      onSuccess?.(uploadedFiles)
      setFileList([])
      setProgress(0)
    } catch (error) {
      console.error('上传失败:', error)
      message.error('文件上传失败,请检查网络连接')
    } finally {
      setUploading(false)
    }
  }, [fileList, onSuccess])

  // ... 其余代码保持不变
}

export default FileUpload
```

---

#### 5.3 修改FileManager保存文件信息

**文件**: `src/pages/FileManager.tsx`

```typescript
const handleUploadSuccess = (uploadedFiles: Array<{ 
  id: string; 
  name: string; 
  size: number;
  url: string;  // ← 新增:公网URL
}>) => {
  uploadedFiles.forEach((file) => {
    addFile({
      id: file.id,
      name: file.name,
      type: 'file',
      size: file.size,
      modifiedAt: new Date().toISOString(),
      parentId: null,
      path: '/',
      shared: false,
      publicUrl: file.url,  // ← 保存公网URL
    })
  })
  message.success(`成功添加 ${uploadedFiles.length} 个文件到列表`)
}
```

---

#### 5.4 修改FileEditor使用公网URL

**文件**: `src/pages/FileEditor.tsx`

```typescript
useEffect(() => {
  if (fileName && fileName !== '未命名文档') {
    const loadFileUrl = async () => {
      try {
        // 从fileStore中获取文件信息
        const file = files.find(f => f.id === fileId)
        
        if (file?.publicUrl) {
          // 有公网URL,直接使用
          setFileUrl(file.publicUrl)
          console.log('✅ 使用公网URL:', file.publicUrl)
          return
        }
        
        // 否则尝试从IndexedDB获取(降级方案)
        if (fileId) {
          const url = await getFileURL(fileId)
          if (url) {
            setFileUrl(url)
            console.log('⚠️ 使用本地Blob URL(Office文档无法预览):', url)
            return
          }
        }
        
        // 最后使用测试URL
        setFileUrl(getDemoFileUrl(fileName))
      } catch (error) {
        console.error('加载文件失败:', error)
      }
    }
    
    loadFileUrl()
  }
}, [fileName, fileId, files])
```

---

## 📊 完整工作流程

```
用户上传文件
    ↓
FileUpload组件
    ↓
POST /api/upload (云服务器)
    ↓
保存到 /opt/files/uploads/{uuid}.pdf
    ↓
返回公网URL: https://files.yourdomain.com/{uuid}.pdf
    ↓
FileManager保存到fileStore
    ↓
用户点击"预览"
    ↓
FileEditor获取publicUrl
    ↓
DocumentViewer加载
    ↓
Office Online Viewer: 
https://view.officeapps.live.com/op/view.aspx?src=https://files.yourdomain.com/{uuid}.docx
    ↓
✅ 成功预览
```

---

## 🔒 安全配置

### 1. 限制文件类型

**Nginx配置**:
```nginx
location ~* \.(exe|sh|bat|cmd)$ {
    deny all;
    return 403;
}
```

**Node.js上传接口**:
```javascript
const allowedTypes = [
  'application/pdf',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'application/vnd.ms-excel',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'application/vnd.ms-powerpoint',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'video/mp4',
  'image/jpeg',
  'image/png',
]

const fileFilter = (req, file, cb) => {
  if (allowedTypes.includes(file.mimetype)) {
    cb(null, true)
  } else {
    cb(new Error('不支持的文件类型'), false)
  }
}

const upload = multer({ 
  storage: storage,
  fileFilter: fileFilter,
  limits: { fileSize: 100 * 1024 * 1024 }
});
```

---

### 2. 添加身份验证

**简单Token验证**:

```javascript
const API_TOKEN = 'your-secret-token'

app.post('/api/upload', (req, res, next) => {
  const token = req.headers['x-api-token']
  if (token !== API_TOKEN) {
    return res.status(401).json({ error: '未授权' })
  }
  next()
}, upload.single('file'), (req, res) => {
  // ... 上传逻辑
})
```

**前端调用**:
```typescript
const response = await axios.post(UPLOAD_SERVER_URL, formData, {
  headers: {
    'Content-Type': 'multipart/form-data',
    'X-API-Token': 'your-secret-token',
  },
})
```

---

### 3. 定期清理旧文件

**定时任务**(crontab):
```bash
# 每天凌晨3点删除7天前的文件
0 3 * * * find /opt/files/uploads -type f -mtime +7 -delete
```

---

## 🧪 测试步骤

### 测试1: 上传文件

1. 打开 http://localhost:3000
2. 进入"文件管理"
3. 点击"上传文件"
4. 选择一个`.docx`文件
5. 点击"开始上传"

**预期结果**:
```
控制台输出:
✅ 准备上传文件: test.docx
📤 上传到: https://files.yourdomain.com/api/upload
✅ 上传成功,公网URL: https://files.yourdomain.com/abc-123.docx
```

---

### 测试2: 预览Office文档

1. 双击刚上传的`.docx`文件
2. **预期结果**:
   ```
   控制台输出:
   ✅ 使用公网URL: https://files.yourdomain.com/abc-123.docx
   📄 Office文档预览URL: https://view.officeapps.live.com/op/view.aspx?src=...
   ✅ Office文档加载成功
   ```
   - ✅ Word文档在iframe中正常显示
   - ✅ 可以滚动查看内容

---

### 测试3: 直接访问文件URL

浏览器访问:
```
https://files.yourdomain.com/abc-123.docx
```

**预期结果**:
- ✅ 浏览器下载文件或显示内容
- ✅ HTTPS锁图标正常
- ✅ 无安全警告

---

## 💰 成本估算

### 方案一: 自有服务器(推荐)

| 项目 | 费用 |
|------|------|
| 服务器 | 已有(0元) |
| 域名 | 可选(约50元/年) |
| SSL证书 | Let's Encrypt(免费) |
| 存储 | 服务器磁盘(取决于容量) |
| **总计** | **≈ 0-50元/年** |

### 方案二: 阿里云OSS

| 项目 | 费用 |
|------|------|
| 存储 | 0.12元/GB/月 |
| 流量 | 0.5元/GB |
| 请求 | 0.01元/万次 |
| **小文件(100GB)** | **≈ 15元/月** |

---

## 📝 总结

✅ **已完成**:
- 详细的1Panel + Nginx部署方案
- Node.js上传服务代码
- 前端集成代码
- 安全配置建议
- 测试步骤

✅ **优势**:
- 利用现有服务器资源
- 成本低廉
- 完全可控
- 数据隐私好

✅ **下一步**:
1. 按照步骤部署Nginx静态文件服务
2. 启动Node.js上传服务
3. 修改前端代码集成
4. 测试上传和预览功能

需要我帮你生成具体的部署脚本或代码吗?
