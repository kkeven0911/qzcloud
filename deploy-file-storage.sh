#!/bin/bash

# ============================================
# 云服务器文件存储服务快速部署脚本
# 适用于: 1Panel面板 + Ubuntu/CentOS
# ============================================

set -e  # 遇到错误立即退出

echo "=========================================="
echo "  云服务器文件存储服务部署脚本"
echo "=========================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 配置变量(请根据实际情况修改)
DOMAIN="files.yourdomain.com"  # 替换为你的域名
UPLOAD_DIR="/opt/files/uploads"
LOG_DIR="/opt/files/logs"
NODE_SERVER_PORT=3001
API_TOKEN=$(openssl rand -hex 32)  # 生成随机API Token

echo -e "${YELLOW}提示: 请在执行前修改脚本中的 DOMAIN 变量${NC}"
echo ""
read -p "按回车继续, 或 Ctrl+C 取消..."

# ============================================
# 步骤1: 创建目录结构
# ============================================
echo ""
echo -e "${GREEN}[1/7] 创建目录结构...${NC}"

mkdir -p $UPLOAD_DIR
mkdir -p $LOG_DIR
chmod 755 $UPLOAD_DIR

echo "✅ 目录创建完成"
echo "   上传目录: $UPLOAD_DIR"
echo "   日志目录: $LOG_DIR"

# ============================================
# 步骤2: 安装Node.js和PM2
# ============================================
echo ""
echo -e "${GREEN}[2/7] 安装Node.js环境...${NC}"

# 检查是否已安装Node.js
if ! command -v node &> /dev/null; then
    echo "正在安装Node.js..."
    
    # Ubuntu/Debian
    if [ -f /etc/debian_version ]; then
        curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
        sudo apt-get install -y nodejs
    # CentOS/RHEL
    elif [ -f /etc/redhat-release ]; then
        curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
        sudo yum install -y nodejs
    fi
else
    echo "✅ Node.js已安装: $(node -v)"
fi

# 安装PM2
if ! command -v pm2 &> /dev/null; then
    echo "正在安装PM2..."
    sudo npm install -g pm2
else
    echo "✅ PM2已安装"
fi

echo "✅ Node.js环境准备完成"

# ============================================
# 步骤3: 创建Node.js上传服务
# ============================================
echo ""
echo -e "${GREEN}[3/7] 创建文件上传服务...${NC}"

SERVER_DIR="/opt/files/upload-server"
mkdir -p $SERVER_DIR

cat > $SERVER_DIR/package.json << 'EOF'
{
  "name": "file-upload-server",
  "version": "1.0.0",
  "description": "File upload server for cloud storage",
  "main": "server.js",
  "dependencies": {
    "express": "^4.18.2",
    "multer": "^1.4.5-lts.1",
    "cors": "^2.8.5",
    "uuid": "^9.0.0"
  }
}
EOF

cat > $SERVER_DIR/server.js << EOF
const express = require('express');
const multer = require('multer');
const cors = require('cors');
const path = require('path');
const { v4: uuidv4 } = require('uuid');
const fs = require('fs');

const app = express();
const PORT = ${NODE_SERVER_PORT};
const API_TOKEN = '${API_TOKEN}';
const UPLOAD_DIR = '${UPLOAD_DIR}';

// 允许跨域
app.use(cors());
app.use(express.json());

// 允许的MIME类型
const ALLOWED_TYPES = [
  'application/pdf',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'application/vnd.ms-excel',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'application/vnd.ms-powerpoint',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'video/mp4',
  'video/avi',
  'video/quicktime',
  'image/jpeg',
  'image/png',
  'image/gif',
  'image/webp',
];

// 配置文件存储
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, UPLOAD_DIR);
  },
  filename: function (req, file, cb) {
    const ext = path.extname(file.originalname);
    const uniqueName = \`\${uuidv4()}\${ext}\`;
    cb(null, uniqueName);
  }
});

const upload = multer({ 
  storage: storage,
  limits: { fileSize: 100 * 1024 * 1024 }, // 100MB
  fileFilter: (req, file, cb) => {
    if (ALLOWED_TYPES.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error('不支持的文件类型: ' + file.mimetype), false);
    }
  }
});

// 身份验证中间件
const authenticate = (req, res, next) => {
  const token = req.headers['x-api-token'];
  if (!token || token !== API_TOKEN) {
    return res.status(401).json({ error: '未授权访问' });
  }
  next();
};

// 上传接口
app.post('/api/upload', authenticate, upload.single('file'), (req, res) => {
  if (!req.file) {
    return res.status(400).json({ error: '没有文件上传' });
  }
  
  const domain = '${DOMAIN}';
  const fileUrl = \`https://\${domain}/\${req.file.filename}\`;
  
  console.log(\`[UPLOAD] \${req.file.originalname} -> \${req.file.filename}\`);
  
  res.json({
    success: true,
    fileId: req.file.filename,
    fileName: req.file.originalname,
    fileSize: req.file.size,
    mimeType: req.file.mimetype,
    fileUrl: fileUrl,
    uploadedAt: new Date().toISOString()
  });
});

// 删除接口
app.delete('/api/upload/:fileId', authenticate, (req, res) => {
  const filePath = path.join(UPLOAD_DIR, req.params.fileId);
  
  if (fs.existsSync(filePath)) {
    fs.unlinkSync(filePath);
    console.log(\`[DELETE] \${req.params.fileId}\`);
    res.json({ success: true, message: '文件已删除' });
  } else {
    res.status(404).json({ error: '文件不存在' });
  }
});

// 获取文件信息
app.get('/api/upload/:fileId', authenticate, (req, res) => {
  const filePath = path.join(UPLOAD_DIR, req.params.fileId);
  
  if (fs.existsSync(filePath)) {
    const stats = fs.statSync(filePath);
    const domain = '${DOMAIN}';
    
    res.json({
      success: true,
      fileId: req.params.fileId,
      fileName: req.params.fileId,
      fileSize: stats.size,
      fileUrl: \`https://\${domain}/\${req.params.fileId}\`,
      uploadedAt: stats.birthtime.toISOString()
    });
  } else {
    res.status(404).json({ error: '文件不存在' });
  }
});

// 健康检查
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

app.listen(PORT, () => {
  console.log(\`🚀 文件上传服务运行在 http://localhost:\${PORT}\`);
  console.log(\`📁 上传目录: \${UPLOAD_DIR}\`);
  console.log(\`🔑 API Token: \${API_TOKEN}\`);
});
EOF

# 安装依赖
cd $SERVER_DIR
npm install

echo "✅ 上传服务创建完成"
echo "   服务目录: $SERVER_DIR"
echo "   API Token: $API_TOKEN"
echo "   ⚠️  请保存好API Token,后续配置需要用到"

# ============================================
# 步骤4: 启动上传服务
# ============================================
echo ""
echo -e "${GREEN}[4/7] 启动上传服务...${NC}"

cd $SERVER_DIR
pm2 delete file-upload 2>/dev/null || true
pm2 start server.js --name "file-upload"
pm2 save
pm2 startup systemd -u $USER --hp /home/$USER 2>/dev/null || true

echo "✅ 上传服务已启动"
echo "   访问地址: http://localhost:$NODE_SERVER_PORT"
echo "   查看日志: pm2 logs file-upload"

# ============================================
# 步骤5: 配置Nginx(通过1Panel或手动)
# ============================================
echo ""
echo -e "${GREEN}[5/7] 配置Nginx静态文件服务...${NC}"

NGINX_CONFIG="/etc/nginx/conf.d/files.conf"

cat > $NGINX_CONFIG << EOF
# HTTP -> HTTPS 重定向
server {
    listen 80;
    server_name ${DOMAIN};
    return 301 https://\$server_name\$request_uri;
}

# HTTPS 服务
server {
    listen 443 ssl http2;
    server_name ${DOMAIN};
    
    # SSL证书(需要先申请)
    ssl_certificate /etc/letsencrypt/live/${DOMAIN}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/${DOMAIN}/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    
    # 文件存储根目录
    root ${UPLOAD_DIR};
    
    # CORS配置
    location / {
        add_header Access-Control-Allow-Origin *;
        add_header Access-Control-Allow-Methods 'GET, HEAD, OPTIONS';
        add_header Access-Control-Allow-Headers 'DNT,X-Mx-ReqToken,Keep-Alive,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type';
        
        if (\$request_method = 'OPTIONS') {
            return 204;
        }
        
        # 启用目录浏览
        autoindex on;
        autoindex_exact_size off;
        autoindex_localtime on;
        
        # 文件缓存
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
    
    # 禁止执行脚本
    location ~* \\.(exe|sh|bat|cmd|php|py|pl)$ {
        deny all;
        return 403;
    }
    
    # 日志
    access_log ${LOG_DIR}/access.log;
    error_log ${LOG_DIR}/error.log;
    
    client_max_body_size 100M;
}
EOF

# 测试Nginx配置
if nginx -t 2>/dev/null; then
    echo "✅ Nginx配置已创建: $NGINX_CONFIG"
    echo "   ⚠️  请先申请SSL证书后再重启Nginx"
else
    echo "⚠️  Nginx未安装或配置有误,请通过1Panel面板配置"
fi

# ============================================
# 步骤6: 申请SSL证书
# ============================================
echo ""
echo -e "${GREEN}[6/7] 申请SSL证书...${NC}"

if command -v certbot &> /dev/null; then
    echo "正在申请Let's Encrypt证书..."
    sudo certbot --nginx -d $DOMAIN --non-interactive --agree-tos --email admin@$DOMAIN
    
    if [ $? -eq 0 ]; then
        echo "✅ SSL证书申请成功"
        
        # 重启Nginx
        sudo systemctl restart nginx
        echo "✅ Nginx已重启"
    else
        echo "⚠️  SSL证书申请失败,请手动通过1Panel申请"
    fi
else
    echo "⚠️  Certbot未安装,请通过1Panel面板申请SSL证书"
    echo "   或者运行: sudo apt install certbot python3-certbot-nginx"
fi

# ============================================
# 步骤7: 创建前端配置文件
# ============================================
echo ""
echo -e "${GREEN}[7/7] 生成前端配置...${NC}"

FRONTEND_CONFIG="src/config/fileStorage.ts"

cat > $FRONTEND_CONFIG << EOF
/**
 * 文件存储配置
 * 自动生成于: $(date)
 */

export const FILE_STORAGE_CONFIG = {
  // 上传服务器地址
  uploadUrl: 'https://${DOMAIN}/api/upload',
  
  // 文件访问基础URL
  baseUrl: 'https://${DOMAIN}',
  
  // API Token(请从环境变量读取,不要硬编码)
  apiToken: '${API_TOKEN}',
  
  // 最大文件大小(100MB)
  maxSize: 100 * 1024 * 1024,
  
  // 允许的文件类型
  allowedTypes: [
    '.pdf', '.doc', '.docx',
    '.xls', '.xlsx',
    '.ppt', '.pptx',
    '.mp4', '.avi', '.mov',
    '.jpg', '.jpeg', '.png', '.gif', '.webp'
  ],
};

// 获取请求头
export const getUploadHeaders = () => ({
  'Content-Type': 'multipart/form-data',
  'X-API-Token': FILE_STORAGE_CONFIG.apiToken,
});
EOF

echo "✅ 前端配置已生成: $FRONTEND_CONFIG"

# ============================================
# 完成
# ============================================
echo ""
echo "=========================================="
echo -e "${GREEN}  部署完成!${NC}"
echo "=========================================="
echo ""
echo "📋 重要信息:"
echo "   域名: https://${DOMAIN}"
echo "   上传API: https://${DOMAIN}/api/upload"
echo "   API Token: ${API_TOKEN}"
echo "   上传目录: ${UPLOAD_DIR}"
echo ""
echo "🔧 管理命令:"
echo "   查看服务状态: pm2 status"
echo "   查看日志: pm2 logs file-upload"
echo "   重启服务: pm2 restart file-upload"
echo "   停止服务: pm2 stop file-upload"
echo ""
echo "📝 下一步:"
echo "   1. 将 src/config/fileStorage.ts 中的配置应用到前端代码"
echo "   2. 修改 FileUpload.tsx 使用新的上传接口"
echo "   3. 测试上传和预览功能"
echo ""
echo "⚠️  安全提示:"
echo "   - 请妥善保管 API Token"
echo "   - 建议将 Token 存入环境变量"
echo "   - 定期清理旧文件释放空间"
echo ""
