# 微软 Office Online Viewer 集成说明

## 📋 功能概述

使用**微软官方免费的 Office Online Viewer 服务**实现 Word、Excel、PPT 文档的在线预览。

---

## ✅ 核心实现

### 1. 微软 Office Online Viewer 服务

**基础链接**:
```
https://view.officeapps.live.com/op/view.aspx?src={URLEncoded文档URL}
```

**支持的文件格式**:
- ✅ `.docx`, `.doc` (Word)
- ✅ `.xlsx`, `.xls` (Excel)
- ✅ `.pptx`, `.ppt` (PowerPoint)

**不支持**:
- ❌ PDF (请使用浏览器原生 iframe 或 PDF.js)

---

### 2. 前端代码实现

#### DocumentViewer 组件

**文件路径**: `src/components/DocumentViewer.tsx`

**核心代码**:

```typescript
// 获取Microsoft Office Online预览链接(官方免费服务)
const getOfficePreviewUrl = (url: string) => {
  // 核心拼接公式:https://view.officeapps.live.com/op/view.aspx?src={URLEncoded文档URL}
  return `https://view.officeapps.live.com/op/view.aspx?src=${encodeURIComponent(url)}`
}

// 渲染Office文档查看器(Word/PPT/Excel)
const renderOfficeViewer = () => {
  // 检查是否为 Blob URL(本地文件)
  const isBlobUrl = fileUrl.startsWith('blob:')
  
  if (isBlobUrl) {
    // Blob URL 无法被微软 Office Online Viewer 访问
    return (
      <div className="w-full h-full flex flex-col items-center justify-center bg-gray-50">
        <Alert
          message="本地文件无法在线预览"
          description={
            <div>
              <p>微软 Office Online Viewer 需要公网可访问的文件 URL。</p>
              <p>当前文件存储在浏览器本地(IndexedDB),无法通过公网访问。</p>
              <p>解决方案:将文件上传到对象存储(阿里云OSS、腾讯云COS等)获取公网 URL。</p>
            </div>
          }
          type="warning"
          showIcon
        />
        <Button
          type="primary"
          icon={<DownloadOutlined />}
          onClick={() => window.open(fileUrl, '_blank')}
        >
          下载并在本地打开
        </Button>
      </div>
    )
  }
  
  // 公网 URL,使用微软 Office Online Viewer
  const previewUrl = getOfficePreviewUrl(fileUrl)
  
  return (
    <div className="w-full h-full bg-white">
      <iframe
        src={previewUrl}
        title={fileName}
        className="w-full h-full border-0"
        onLoad={() => setLoading(false)}
        onError={() => setError('Office文档加载失败,请检查文件URL是否可公网访问')}
      />
    </div>
  )
}
```

---

### 3. HTML 示例

```html
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>微软Office文档在线预览演示</title>
    <style>
        .preview-container {
            width: 100%;
            height: 600px; /* 根据需要调整高度 */
            border: 1px solid #ccc;
        }
        iframe {
            width: 100%;
            height: 100%;
            border: none;
        }
    </style>
</head>
<body>
    <h2>在线预览 Word 文档</h2>
    <div class="preview-container">
        <iframe src="https://view.officeapps.live.com/op/view.aspx?src=https%3A%2F%2Fcalibre-vga.com%2Fdownloads%2Fsamples%2Fdemo.docx"></iframe>
    </div>
</body>
</html>
```

---

## 🔧 关键修改

### 1. **DocumentViewer.tsx** - 使用 view.aspx 接口

**修改前** ❌
```typescript
const getOfficePreviewUrl = (url: string) => {
  return `https://view.officeapps.live.com/op/embed.aspx?src=${encodeURIComponent(url)}`
}
```

**修改后** ✅
```typescript
const getOfficePreviewUrl = (url: string) => {
  // 核心拼接公式:https://view.officeapps.live.com/op/view.aspx?src={URLEncoded文档URL}
  return `https://view.officeapps.live.com/op/view.aspx?src=${encodeURIComponent(url)}`
}
```

**改进点**:
- ✅ 使用官方推荐的 `view.aspx` 接口(而非 `embed.aspx`)
- ✅ 添加详细的注释说明
- ✅ 增加 Blob URL 检测和处理逻辑

---

### 2. **FileEditor.tsx** - 更新测试文件URL

**修改前** ❌
```typescript
// Word 测试文件
if (ext === 'doc' || ext === 'docx') {
  return 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf' // ❌ 这是PDF!
}
```

**修改后** ✅
```typescript
// Word 测试文件(公网可访问的 .docx 文件)
if (ext === 'doc' || ext === 'docx') {
  return 'https://calibre-vga.com/downloads/samples/demo.docx' // ✅ 真实的Word文件
}

// Excel 测试文件(公网可访问的 .xlsx 文件)
if (ext === 'xls' || ext === 'xlsx') {
  return 'https://calibre-vga.com/downloads/samples/demo.xlsx'
}

// PPT 测试文件(公网可访问的 .pptx 文件)
if (ext === 'ppt' || ext === 'pptx') {
  return 'https://calibre-vga.com/downloads/samples/demo.pptx'
}
```

**改进点**:
- ✅ 使用真实的 Office 文件格式(而非PDF代替)
- ✅ 使用公网可访问的HTTPS URL
- ✅ 添加详细注释说明

---

### 3. **Blob URL 处理逻辑**

**问题**: IndexedDB 中的文件生成的是 Blob URL(如 `blob:http://localhost:3000/xxx`),这种 URL 只能在本地浏览器中访问,微软服务无法获取。

**解决方案**:
```typescript
const isBlobUrl = fileUrl.startsWith('blob:')

if (isBlobUrl) {
  // 显示友好提示,引导用户下载文件
  return (
    <Alert
      message="本地文件无法在线预览"
      description="微软 Office Online Viewer 需要公网可访问的文件 URL。"
      type="warning"
    />
  )
}
```

---

## 🎯 使用流程

### 场景1: 公网文件预览

```
用户上传文件到对象存储(阿里云OSS/腾讯云COS)
    ↓
获取公网 HTTPS URL
    ↓
点击"预览"按钮
    ↓
FileEditor 传递 fileUrl 给 DocumentViewer
    ↓
DocumentViewer 检测到是公网URL
    ↓
调用 getOfficePreviewUrl(fileUrl)
    ↓
生成: https://view.officeapps.live.com/op/view.aspx?src={encoded_url}
    ↓
iframe 加载微软服务
    ↓
✅ 文档在线预览成功
```

### 场景2: 本地文件(IndexedDB)

```
用户上传文件到浏览器(IndexedDB)
    ↓
生成 Blob URL (blob:http://localhost:3000/xxx)
    ↓
点击"预览"按钮
    ↓
FileEditor 传递 Blob URL 给 DocumentViewer
    ↓
DocumentViewer 检测到是 Blob URL
    ↓
显示警告提示:"本地文件无法在线预览"
    ↓
提供"下载"按钮
    ↓
用户下载文件后在本地打开
```

---

## 📊 测试步骤

### 1. 测试公网文件预览

1. 打开 http://localhost:3000
2. 进入"文件管理"页面
3. 双击一个 `.docx` 文件(如"教学大纲.docx")
4. **预期结果**:
   - 控制台输出:
     ```
     📄 Office文档预览URL: https://view.officeapps.live.com/op/view.aspx?src=https%3A%2F%2Fcalibre-vga.com%2Fdownloads%2Fsamples%2Fdemo.docx
     📄 原始文件URL: https://calibre-vga.com/downloads/samples/demo.docx
     ✅ Office文档加载成功
     ```
   - iframe 中显示 Word 文档内容 ✅

### 2. 测试本地文件提示

1. 上传一个 `.docx` 文件到系统
2. 点击"预览"按钮
3. **预期结果**:
   - 控制台输出:
     ```
     ✅ 从 IndexedDB 加载文件: xxx.docx ID: xxx
     📝 文件URL类型: Blob URL (本地)
     ```
   - 显示警告提示:"本地文件无法在线预览" ✅
   - 提供"下载"按钮 ✅

### 3. 验证URL编码

打开浏览器控制台,检查生成的预览URL:

```javascript
// 原始URL
https://calibre-vga.com/downloads/samples/demo.docx

// 编码后的URL
https%3A%2F%2Fcalibre-vga.com%2Fdownloads%2Fsamples%2Fdemo.docx

// 完整预览URL
https://view.officeapps.live.com/op/view.aspx?src=https%3A%2F%2Fcalibre-vga.com%2Fdownloads%2Fsamples%2Fdemo.docx
```

✅ URL正确编码,特殊字符(`:` `/`)已转换为 `%3A` `%2F`

---

## ⚠️ 重要注意事项

### 1. 公网URL要求

**必须满足**:
- ✅ HTTPS 协议
- ✅ 公网可访问(不能是 localhost 或内网地址)
- ✅ 支持 CORS 跨域请求
- ✅ 文件扩展名正确(.docx/.xlsx/.pptx等)

**常见错误**:
```
❌ http://localhost:3000/files/demo.docx  (本地地址)
❌ blob:http://localhost:3000/xxx         (Blob URL)
❌ ftp://example.com/file.docx            (非HTTP协议)
❌ https://intranet.company.com/file.docx (内网地址)
```

### 2. 文件大小限制

**微软服务限制**:
- 最大文件大小: 10 MB
- 超过限制会显示错误提示

**建议**:
- 上传前压缩文档
- 移除不必要的图片和宏
- 对于大文件,提供下载选项

### 3. 安全性考虑

**微软服务的限制**:
- 不支持加密的文档
- 不支持带宏的文档(.docm/.xlsm/.pptm)
- 不支持受密码保护的文档

**建议**:
- 上传前移除宏和密码保护
- 对于敏感文档,考虑使用其他预览方案

### 4. 浏览器兼容性

**支持的浏览器**:
- ✅ Chrome/Edge (最佳体验)
- ✅ Firefox
- ✅ Safari
- ⚠️ IE 11 (部分功能可能受限)

---

## 🚀 生产环境部署建议

### 方案1: 使用对象存储(推荐)

**步骤**:
1. 注册阿里云OSS/腾讯云COS/AWS S3
2. 创建存储桶(Bucket)
3. 配置CORS规则:
   ```json
   {
     "AllowedOrigins": ["*"],
     "AllowedMethods": ["GET", "HEAD"],
     "AllowedHeaders": ["*"]
   }
   ```
4. 上传文件时设置公共读权限
5. 获取公网HTTPS URL
6. 将URL传递给微软服务

**示例代码**:
```typescript
import OSS from 'ali-oss'

const client = new OSS({
  region: 'oss-cn-hangzhou',
  accessKeyId: 'your-access-key-id',
  accessKeySecret: 'your-access-key-secret',
  bucket: 'your-bucket-name'
})

// 上传文件
const uploadFile = async (file: File) => {
  const result = await client.put(`files/${file.name}`, file)
  return result.url // 返回公网URL
}

// 生成预览URL
const previewUrl = `https://view.officeapps.live.com/op/view.aspx?src=${encodeURIComponent(await uploadFile(file))}`
```

### 方案2: 自建文件服务器

**步骤**:
1. 搭建Nginx/Apache文件服务器
2. 配置HTTPS证书(Let's Encrypt免费)
3. 配置CORS头:
   ```nginx
   add_header Access-Control-Allow-Origin *;
   add_header Access-Control-Allow-Methods GET, HEAD;
   ```
4. 确保文件可通过公网访问

### 方案3: 使用CDN加速

**优势**:
- 加快文件加载速度
- 降低服务器负载
- 提高用户体验

**配置**:
```
用户 → CDN → 对象存储/文件服务器
```

---

## 📝 与其他方案的对比

| 特性 | 微软 Office Online | Google Docs Viewer | OnlyOffice | PDF.js |
|------|-------------------|-------------------|------------|--------|
| **费用** | ✅ 免费 | ✅ 免费 | ❌ 需付费/自托管 | ✅ 免费 |
| **安装** | ✅ 无需安装 | ✅ 无需安装 | ❌ 需部署服务器 | ✅ 前端库 |
| **支持格式** | Word/Excel/PPT | Word/Excel/PPT/PDF | Word/Excel/PPT/PDF | 仅PDF |
| **编辑功能** | ❌ 仅预览 | ❌ 仅预览 | ✅ 支持编辑 | ❌ 仅预览 |
| **离线可用** | ❌ 需要网络 | ❌ 需要网络 | ✅ 可离线 | ✅ 可离线 |
| **自定义** | ❌ 不可定制 | ❌ 不可定制 | ✅ 高度定制 | ✅ 高度定制 |
| **隐私性** | ⚠️ 文件传到微软 | ⚠️ 文件传到Google | ✅ 数据自控 | ✅ 数据自控 |
| **稳定性** | ✅ 微软保障 | ✅ Google保障 | ⚠️ 依赖自托管 | ✅ 稳定 |

**推荐场景**:
- **快速预览**: 微软 Office Online (本方案)
- **在线编辑**: OnlyOffice
- **PDF预览**: PDF.js
- **高隐私要求**: 自托管方案

---

## 🔍 常见问题排查

### 问题1: iframe 显示空白

**可能原因**:
1. URL不是公网可访问的HTTPS地址
2. 文件不存在或路径错误
3. CORS配置不正确

**解决方法**:
```javascript
// 1. 检查URL是否正确
console.log('预览URL:', previewUrl)

// 2. 在浏览器中直接打开预览URL
window.open(previewUrl, '_blank')

// 3. 检查浏览器控制台是否有CORS错误
```

### 问题2: 显示"无法加载文档"

**可能原因**:
1. 文件大小超过10MB
2. 文件格式不支持
3. 文件损坏

**解决方法**:
```javascript
// 1. 检查文件大小
console.log('文件大小:', fileSize / 1024 / 1024, 'MB')

// 2. 确认文件扩展名
console.log('文件扩展名:', fileName.split('.').pop())

// 3. 尝试在本地打开文件,确认文件未损坏
```

### 问题3: 加载速度慢

**可能原因**:
1. 文件太大
2. 网络延迟
3. 微软服务器响应慢

**解决方法**:
```javascript
// 1. 优化文件大小
// - 压缩图片
// - 移除不必要的元素

// 2. 使用CDN加速
// - 阿里云CDN
// - 腾讯云CDN

// 3. 添加加载动画
<Spin spinning={loading} tip="正在加载文档..." />
```

---

## 📚 参考资源

### 官方文档
- [Microsoft Office Online Viewer](https://products.office.com/en-us/office-online/view-office-documents-online)
- [Office Web Apps Server](https://docs.microsoft.com/en-us/officeonlineserver/)

### 测试文件
- [Calibre VGA Samples](https://calibre-vga.com/downloads/samples/)
  - demo.docx
  - demo.xlsx
  - demo.pptx

### 相关技术
- [URL Encoding](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/encodeURIComponent)
- [iframe Security](https://developer.mozilla.org/en-US/docs/Web/HTML/Element/iframe#security_considerations)
- [CORS Configuration](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)

---

## ✨ 总结

✅ **已完成**:
- 使用微软官方 `view.aspx` 接口
- 正确的URL编码处理
- Blob URL检测和友好提示
- 更新测试文件为真实的Office格式
- 添加详细的控制台日志

✅ **优势**:
- 完全免费,无需部署
- 支持主流Office格式
- 微软官方服务,稳定可靠
- 集成简单,只需拼接URL

✅ **限制**:
- 需要公网可访问的HTTPS URL
- 不支持本地Blob URL
- 文件大小限制10MB
- 仅预览,不支持编辑

✅ **下一步建议**:
- 对接对象存储服务(阿里云OSS/腾讯云COS)
- 实现文件自动上传并获取公网URL
- 添加文件压缩和优化功能
- 考虑集成OnlyOffice实现在线编辑
