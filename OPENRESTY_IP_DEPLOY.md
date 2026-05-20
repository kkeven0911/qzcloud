# OpenResty + IP地址 快速部署指南

> **适用场景**: 
> - 使用OpenResty而非Nginx
> - 使用IP地址(120.48.138.245)而非域名
> - 1Panel面板管理

---

## ⚠️ 重要说明

### IP地址的限制

**问题**: IP地址无法申请Let's Encrypt免费SSL证书

**原因**: Let's Encrypt只支持域名,不支持纯IP地址

**解决方案**(三选一):

| 方案 | 难度 | 成本 | 推荐度 |
|------|------|------|--------|
| **方案A: 使用HTTP(不加密)** | ⭐ | 免费 | ✅✅ (最简单) |
| **方案B: 自签名SSL证书** | ⭐⭐ | 免费 | ✅✅✅ (有警告) |
| **方案C: 购买域名+SSL证书** | ⭐ | 50-100元/年 | ✅✅✅✅✅ (最专业) |

**本教程采用方案A(HTTP)**,因为最简单。如果需要HTTPS,请参考方案B或C。

---

## 🚀 方案A: 使用HTTP(最简单,推荐新手)

### 第1步: 确认OpenResty配置目录

```bash
# 查找OpenResty安装位置
sudo find / -name "openresty" -type d 2>/dev/null | head -5

# 常见路径:
# /usr/local/openresty/
# /opt/1panel/apps/openresty/
```

**假设你的路径是**: `/usr/local/openresty/`

---

### 第2步: 创建配置文件

```bash
# 创建配置目录(如果不存在)
sudo mkdir -p /usr/local/openresty/nginx/conf/conf.d

# 创建配置文件
sudo nano /usr/local/openresty/nginx/conf/conf.d/files.conf
```

**复制以下内容粘贴进去**:

```nginx
server {
    listen 80;
    server_name 120.48.138.245;  # 你的服务器IP
    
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
        
        # 启用目录浏览
        autoindex on;
        autoindex_exact_size off;
        autoindex_localtime on;
        
        # 文件缓存
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
    
    # 禁止执行脚本
    location ~* \.(exe|sh|bat|cmd|php|py|pl)$ {
        deny all;
        return 403;
    }
    
    # 日志
    access_log /opt/files/logs/access.log;
    error_log /opt/files/logs/error.log;
    
    # 上传大小限制
    client_max_body_size 100M;
}
```

**保存退出**:
- `Ctrl + X`
- `Y`
- `Enter`

---

### 第3步: 测试并重载配置

```bash
# 测试配置是否正确
sudo /usr/local/openresty/bin/openresty -t

# 预期输出:
# nginx: the configuration file /usr/local/openresty/nginx/conf/nginx.conf syntax is ok
# nginx: configuration file /usr/local/openresty/nginx/conf/nginx.conf test is successful

# 重载配置(不中断服务)
sudo /usr/local/openresty/bin/openresty -s reload
```

---

### 第4步: 测试文件访问

```bash
# 创建测试文件
echo "Hello OpenResty" > /opt/1panel/www/sites/uploads/index/files/test.txt

# 浏览器访问
http://120.48.138.245/test.txt
```

**预期结果**:
- ✅ 浏览器显示 "Hello OpenResty"
- ⚠️ 浏览器提示"不安全"(因为是HTTP,正常现象)

---

### 第5步: 修改前端配置

**文件**: `src/config/fileStorage.ts`

```typescript
export const FILE_STORAGE_CONFIG = {
  // 使用HTTP协议(因为没有SSL证书)
  uploadUrl: 'http://120.48.138.245/api/upload',
  baseUrl: 'http://120.48.138.245',
  
  apiToken: '你的API-Token',
  maxSize: 100 * 1024 * 1024,
  allowedTypes: [
    '.pdf', '.doc', '.docx',
    '.xls', '.xlsx',
    '.ppt', '.pptx',
    '.mp4', '.avi', '.mov',
    '.jpg', '.jpeg', '.png', '.gif', '.webp'
  ],
};
```

**注意**: 使用 `http://` 而不是 `https://`

---

## 🔒 方案B: 自签名SSL证书(中等难度)

如果你需要HTTPS但不想购买域名,可以创建自签名证书。

### 第1步: 生成自签名证书

```bash
# 创建证书目录
sudo mkdir -p /etc/ssl/self-signed

# 生成私钥和证书
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/self-signed/server.key \
  -out /etc/ssl/self-signed/server.crt \
  -subj "/C=CN/ST=Beijing/L=Beijing/O=MyCompany/CN=120.48.138.245"
```

---

### 第2步: 修改OpenResty配置

```bash
sudo nano /usr/local/openresty/nginx/conf/conf.d/files.conf
```

**完整配置**:

```nginx
# HTTP重定向到HTTPS
server {
    listen 80;
    server_name 120.48.138.245;
    return 301 https://$server_name$request_uri;
}

# HTTPS服务
server {
    listen 443 ssl http2;
    server_name 120.48.138.245;
    
    # 自签名证书
    ssl_certificate /etc/ssl/self-signed/server.crt;
    ssl_certificate_key /etc/ssl/self-signed/server.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    
    # 文件存储根目录
    root /opt/1panel/www/sites/uploads/index/files;
    
    location / {
        add_header Access-Control-Allow-Origin *;
        add_header Access-Control-Allow-Methods 'GET, HEAD, OPTIONS';
        add_header Access-Control-Allow-Headers 'DNT,X-Mx-ReqToken,Keep-Alive,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type';
        
        if ($request_method = 'OPTIONS') {
            return 204;
        }
        
        autoindex on;
        autoindex_exact_size off;
        autoindex_localtime on;
        
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
    
    location ~* \.(exe|sh|bat|cmd|php|py|pl)$ {
        deny all;
        return 403;
    }
    
    access_log /opt/files/logs/access.log;
    error_log /opt/files/logs/error.log;
    
    client_max_body_size 100M;
}
```

---

### 第3步: 重载配置

```bash
sudo /usr/local/openresty/bin/openresty -t
sudo /usr/local/openresty/bin/openresty -s reload
```

---

### 第4步: 测试HTTPS访问

```bash
# 浏览器访问
https://120.48.138.245/test.txt
```

**预期结果**:
- ⚠️ 浏览器显示"您的连接不是私密连接"
- ⚠️ 点击"高级" → "继续访问"
- ✅ 可以正常访问文件
- 🔒 地址栏显示HTTPS(但有红色警告)

**注意**: 自签名证书会在所有浏览器中显示安全警告,这是正常的。

---

### 第5步: 修改前端配置

```typescript
export const FILE_STORAGE_CONFIG = {
  uploadUrl: 'https://120.48.138.245/api/upload',
  baseUrl: 'https://120.48.138.245',
  apiToken: '你的API-Token',
  // ... 其他配置
};
```

---

## 💰 方案C: 购买域名(最专业,强烈推荐)

### 为什么推荐购买域名?

1. ✅ 可以申请免费的Let's Encrypt SSL证书
2. ✅ 浏览器无安全警告
3. ✅ 更专业,易于记忆
4. ✅ 成本低(约50元/年)

---

### 步骤1: 购买域名

**推荐平台**:
- 阿里云域名: https://wanwang.aliyun.com
- 腾讯云域名: https://dnspod.cloud.tencent.com
- Namecheap: https://www.namecheap.com

**选择便宜的域名后缀**:
- `.xyz`: 约10元/年
- `.top`: 约15元/年
- `.site`: 约20元/年
- `.com`: 约60元/年

---

### 步骤2: 域名解析

1. **登录域名控制台**
2. **添加DNS记录**:
   ```
   类型: A
   主机记录: files (或 @)
   记录值: 120.48.138.245
   TTL: 600
   ```

3. **等待生效**(通常5-10分钟)

4. **测试解析**:
   ```bash
   ping files.yourdomain.com
   # 应该返回 120.48.138.245
   ```

---

### 步骤3: 申请SSL证书

**通过1Panel面板**(推荐):
1. 登录1Panel
2. 进入"网站"
3. 创建网站,域名填 `files.yourdomain.com`
4. 点击"SSL"标签
5. 选择"Let's Encrypt"
6. 点击"申请证书"
7. 等待自动完成

**或通过命令行**:
```bash
# 安装Certbot
sudo apt install certbot python3-certbot-nginx

# 申请证书
sudo certbot --nginx -d files.yourdomain.com

# 自动续期
sudo crontab -e
# 添加:
0 2 * * * /usr/bin/certbot renew --quiet
```

---

### 步骤4: 配置OpenResty

```nginx
server {
    listen 80;
    server_name files.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name files.yourdomain.com;
    
    # Let's Encrypt证书
    ssl_certificate /etc/letsencrypt/live/files.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/files.yourdomain.com/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    
    root /opt/1panel/www/sites/uploads/index/files;
    
    location / {
        add_header Access-Control-Allow-Origin *;
        add_header Access-Control-Allow-Methods 'GET, HEAD, OPTIONS';
        add_header Access-Control-Allow-Headers 'DNT,X-Mx-ReqToken,Keep-Alive,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type';
        
        if ($request_method = 'OPTIONS') {
            return 204;
        }
        
        autoindex on;
        autoindex_exact_size off;
        autoindex_localtime on;
        
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
    
    location ~* \.(exe|sh|bat|cmd|php|py|pl)$ {
        deny all;
        return 403;
    }
    
    access_log /opt/files/logs/access.log;
    error_log /opt/files/logs/error.log;
    
    client_max_body_size 100M;
}
```

---

### 步骤5: 测试

```bash
# 浏览器访问
https://files.yourdomain.com/test.txt
```

**预期结果**:
- ✅ HTTPS绿色锁图标
- ✅ 无安全警告
- ✅ 文件正常显示

---

### 步骤6: 修改前端配置

```typescript
export const FILE_STORAGE_CONFIG = {
  uploadUrl: 'https://files.yourdomain.com/api/upload',
  baseUrl: 'https://files.yourdomain.com',
  apiToken: '你的API-Token',
  // ... 其他配置
};
```

---

## 📊 三种方案对比

| 特性 | 方案A(HTTP) | 方案B(自签名) | 方案C(域名) |
|------|------------|--------------|------------|
| **配置难度** | ⭐ 最简单 | ⭐⭐ 中等 | ⭐⭐ 中等 |
| **成本** | 免费 | 免费 | 50-100元/年 |
| **安全性** | ❌ 无加密 | ⚠️ 有加密但警告 | ✅ 完全安全 |
| **浏览器警告** | ⚠️ "不安全" | ⚠️ "证书无效" | ✅ 无警告 |
| **Office Online支持** | ❌ 不支持 | ❌ 不支持 | ✅ 支持 |
| **专业性** | ⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| **推荐场景** | 内网测试 | 个人项目 | 生产环境 |

---

## 🎯 我的建议

### 如果你是新手:

**先用方案A(HTTP)**快速验证功能:
1. 配置简单,5分钟搞定
2. 可以立即测试上传和预览
3. 后续可以随时升级到HTTPS

### 如果要正式使用:

**必须用方案C(域名)**:
1. Microsoft Office Online Viewer **要求HTTPS**
2. 用户体验最好
3. 成本很低(50元/年)
4. 一劳永逸

### 如果只是自己用:

**可以用方案B(自签名)**:
1. 有HTTPS加密
2. 免费
3. 但每次访问都要点"继续"
4. Office Online不支持

---

## 🔧 OpenResty常用命令

```bash
# 测试配置
sudo /usr/local/openresty/bin/openresty -t

# 重载配置(不中断服务)
sudo /usr/local/openresty/bin/openresty -s reload

# 重启服务
sudo systemctl restart openresty

# 查看状态
sudo systemctl status openresty

# 查看错误日志
sudo tail -f /usr/local/openresty/nginx/logs/error.log

# 查看访问日志
sudo tail -f /usr/local/openresty/nginx/logs/access.log
```

---

## ❓ 常见问题

### Q1: OpenResty配置文件在哪里?

```bash
# 查找方法
sudo find / -name "nginx.conf" 2>/dev/null | grep openresty

# 常见位置:
# /usr/local/openresty/nginx/conf/nginx.conf
# /opt/1panel/apps/openresty/openresty/nginx/conf/nginx.conf
```

---

### Q2: 如何确认OpenResty正在运行?

```bash
# 方法1: 检查进程
ps aux | grep openresty

# 方法2: 检查端口
sudo netstat -tlnp | grep :80

# 方法3: 系统服务
sudo systemctl status openresty
```

---

### Q3: 重载配置后没生效?

```bash
# 强制重启
sudo systemctl restart openresty

# 或
sudo /usr/local/openresty/bin/openresty -s stop
sudo /usr/local/openresty/bin/openresty
```

---

### Q4: 1Panel管理的OpenResty如何配置?

**通过1Panel面板**:
1. 登录1Panel
2. 进入"网站"
3. 点击"创建网站"
4. 选择"反向代理"或"静态网站"
5. 配置域名和根目录
6. 在"配置文件"标签中自定义配置

**或手动编辑**:
```bash
# 1Panel的OpenResty配置通常在:
/opt/1panel/apps/openresty/openresty/www/sites/

# 找到对应的站点目录,编辑conf文件
sudo nano /opt/1panel/apps/openresty/openresty/www/sites/your-site/conf/nginx.conf
```

---

### Q5: CORS跨域问题?

确保配置中包含:
```nginx
add_header Access-Control-Allow-Origin *;
add_header Access-Control-Allow-Methods 'GET, HEAD, OPTIONS';
add_header Access-Control-Allow-Headers 'DNT,X-Mx-ReqToken,Keep-Alive,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type';

if ($request_method = 'OPTIONS') {
    return 204;
}
```

---

## 📝 总结

✅ **已完成**:
- OpenResty配置方法
- 三种HTTPS方案详解
- IP地址和域名的区别
- 完整的配置示例
- 常见问题解答

✅ **下一步**:
1. 根据你的需求选择方案(A/B/C)
2. 按照对应步骤配置
3. 测试文件访问
4. 集成到前端代码

✅ **推荐**:
- 测试阶段: 方案A(HTTP)
- 生产环境: 方案C(域名+HTTPS)

需要我帮你配置具体的方案吗?
