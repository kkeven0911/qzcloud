# WPS与GitHub集成使用指南

本文档介绍如何在学智云盘系统中使用WPS在线编辑器结合GitHub进行文件预览和编辑。

## 功能概述

学智云盘系统已集成WPS Web Office在线编辑器，支持用户在浏览器中直接编辑Word、Excel、PowerPoint文档，并能将修改后的文件保存回GitHub仓库。

## 系统架构

```
用户操作
    ↓
FileEditor页面
    ↓
WpsEditor组件
    ↓
WPS WebOffice SDK
    ↓
文件编辑/预览
    ↓
保存时调用GitHub API
    ↓
更新GitHub仓库中的文件
```

## 配置步骤

### 1. 准备GitHub仓库

1. 创建一个公共仓库，例如名为 `file-storage`
2. 启用GitHub Pages功能
3. 记下你的GitHub用户名

### 2. 生成GitHub Token

1. 进入GitHub设置页面
2. 选择Developer settings → Personal access tokens → Tokens(classic)
3. 点击"Generate new token"
4. 勾选`repo`权限
5. 生成并保存Token

### 3. 配置环境变量

在项目根目录的 [.env](file:///e:/01---研究生产品事业部（2026）/01------售前项目/01----项目工作/湖南工程学院【投标】\【投标】20260525/demo/xueZhiCloudDrive/.env) 文件中配置：

```env
VITE_GITHUB_TOKEN=your_actual_token_here
VITE_GITHUB_OWNER=your_github_username  
VITE_GITHUB_REPO=file-storage
```

### 4. 配置文件存储

修改 [src/config/fileStorage.ts](file:///e:/01---研究生产品事业部（2026）/01------售前项目/01----项目工作/湖南工程学院【投标】\【投标】20260525/demo/xueZhiCloudDrive/src/config/fileStorage.ts) 中的配置：

```typescript
const GITHUB_USERNAME = 'your_github_username'
const GITHUB_REPO = 'file-storage'
```

## 使用方法

### 1. 文件预览和编辑

1. 在文件管理页面上传或选择一个Office文档（Word、Excel、PowerPoint）
2. 双击文件名进入编辑页面
3. 系统会自动识别文件类型
4. 对于Office文档，会加载WPS编辑器；对于其他类型文件，使用相应的预览器

### 2. 文件编辑和保存

1. 在WPS编辑器中进行文档编辑
2. 点击"保存"按钮
3. 系统会调用GitHub API将修改后的文件保存回GitHub仓库
4. 保存成功后会显示提示信息

## 技术实现

### WpsEditor组件 ([src/components/WpsEditor.tsx](file:///e:/01---研究生产品事业部（2026）/01------售前项目/01----项目工作/湖南工程学院【投标】\【投标】20260525/demo/xueZhiCloudDrive/src/components/WpsEditor.tsx))

- 动态加载WPS WebOffice SDK
- 根据文件类型初始化相应的编辑器
- 提供保存和下载功能

### 文件保存逻辑

```typescript
// 从WPS导出为Blob
const blob = await wpsInstanceRef.current.exportAsBlob({
  fileType: ext,
})

// 上传到GitHub
const putRes = await fetch(ghApi, {
  method: 'PUT',
  headers: {
    'Authorization': `token ${GITHUB_CONFIG.token}`,
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    message: `在线编辑保存: ${fileName} - ${new Date().toLocaleString()}`,
    content: base64Data.split(',')[1],
    sha: fileSha
  })
})
```

## 支持的文件类型

- Word文档: .doc, .docx
- Excel表格: .xls, .xlsx  
- PowerPoint演示文稿: .ppt, .pptx
- PDF文档: .pdf（仅预览）
- 其他: 图片、视频（预览功能）

## 注意事项

1. **安全性**: GitHub Token不应在生产环境中暴露在前端，建议使用后端代理
2. **文件大小**: 单个文件不超过100MB
3. **网络**: 需要能访问WPS CDN (`https://wwo.wps.cn`)
4. **权限**: 确保GitHub Token具有足够的仓库权限

## 故障排除

### WPS SDK加载失败
- 检查网络连接
- 确认能访问`https://wwo.wps.cn`

### 文件保存失败
- 检查GitHub Token是否正确
- 确认仓库名称和用户名配置正确
- 检查文件路径和权限

### 预览问题
- 确认文件URL可通过公网访问
- 检查文件格式是否支持