# WPS结合GitHub文件预览和编辑使用说明

## 功能概述

学智云盘现已集成WPS Web Office编辑器，支持用户在线预览和编辑Office文档，并通过GitHub作为文件存储后端。用户可以在浏览器中直接编辑Word、Excel、PowerPoint文档，并将修改后的内容保存回GitHub。

## 实现架构

```
用户操作 → FileEditor页面 → WpsEditor组件 → WPS WebOffice SDK → GitHub API → GitHub仓库
```

## 环境配置

### 1. 创建GitHub仓库

1. 登录GitHub账户
2. 创建新的公共仓库，命名为`file-storage`
3. 在仓库设置中启用GitHub Pages：
   - 进入仓库Settings → Pages
   - Source选择：Branch: main, folder: /
   - 保存设置

### 2. 生成GitHub Token

1. 进入GitHub Settings → Developer settings → Personal access tokens → Tokens (classic)
2. 点击"Generate new token"
3. 设置Token名称，例如"学智云盘文件上传"
4. 选择过期时间
5. 勾选权限：`repo`（完全控制私有仓库）
6. 生成并保存Token（只显示一次）

### 3. 配置环境变量

在项目根目录创建`.env`文件：

```env
# GitHub配置
VITE_GITHUB_TOKEN=ghp_your_github_token_here
VITE_GITHUB_OWNER=your_github_username
VITE_GITHUB_REPO=file-storage
```

> **注意**：请勿将`.env`文件提交到版本控制系统，在`.gitignore`中应包含`.env`

### 4. 更新配置文件

修改[config/fileStorage.ts](file:///e:/01---研究生产品事业部（2026）/01------售前项目/01----项目工作/湖南工程学院【投标】\【投标】20260525/demo/xueZhiCloudDrive/src/config/fileStorage.ts)中的GitHub用户名和仓库名：

```typescript
const GITHUB_USERNAME = 'your_github_username'
const GITHUB_REPO = 'file-storage'
```

## 使用流程

### 1. 上传文件到GitHub

1. 将需要编辑的Office文档（.docx/.xlsx/.pptx）上传到GitHub仓库
2. 等待GitHub Pages部署完成（通常1-2分钟）

### 2. 在系统中编辑文件

1. 启动学智云盘系统：`npm run dev`
2. 进入文件管理页面
3. 双击需要编辑的Office文档
4. 系统会自动跳转到文件编辑页面
5. WPS编辑器加载完成后即可开始编辑

### 3. 保存修改

1. 编辑完成后，点击编辑器顶部的"保存"按钮
2. 系统会将修改后的内容通过GitHub API保存回仓库
3. 保存成功会有提示信息

## 技术实现细节

### WPS编辑器集成

- 使用WPS WebOffice SDK（通过CDN加载）
- 支持Word、Excel、PowerPoint文档的在线编辑
- PDF文档为只读预览模式，不显示保存按钮

### 文件类型处理策略

| 文件类型 | 组件 | 可编辑 | 保存按钮 | 说明 |
|---------|------|--------|---------|------|
| Word (.docx) | WpsEditor | ✅ | ✅ | 完整编辑功能 |
| Excel (.xlsx) | WpsEditor | ✅ | ✅ | 完整编辑功能 |
| PPT (.pptx) | WpsEditor | ✅ | ✅ | 完整编辑功能 |
| PDF (.pdf) | WpsEditor | ❌ | ❌ | 仅预览,隐藏保存按钮 |
| 视频 (.mp4) | DocumentViewer | ❌ | ❌ | 视频播放器 |
| 图片 (.jpg/.png) | DocumentViewer | ❌ | ❌ | 图片查看器 |

### GitHub API交互流程

1. 获取当前文件的SHA值（用于更新现有文件）
2. 将编辑后的文件转换为Base64编码
3. 通过GitHub Contents API上传文件
4. 提交消息包含编辑时间和文件名信息

## 注意事项

### 安全考虑

- GitHub Token仅用于前端访问，生产环境建议使用后端代理
- 定期更换Token以增强安全性
- 确保`.env`文件不在版本控制中

### 文件大小限制

- GitHub单个文件最大100MB
- 仓库总大小建议不超过1GB
- 超大文件会影响编辑器加载速度

### 网络要求

- WPS SDK需要从外部CDN加载（https://wwo.wps.cn）
- GitHub API需要稳定的网络连接
- 网络不稳定可能导致加载失败

## 常见问题

### WPS SDK加载失败

**问题**: `WPS SDK加载失败,请检查网络连接`
**解决方案**: 检查网络连接，尝试科学上网或更换网络环境

### 文件打开失败

**问题**: `文件打开失败,请检查文件URL是否可访问`
**解决方案**: 确认文件URL可通过GitHub Pages访问，等待部署完成

### 保存失败 - 401 Unauthorized

**问题**: `保存失败: Bad credentials`
**解决方案**: 检查GitHub Token是否正确且具有足够权限

### 保存失败 - 404 Not Found

**问题**: `保存失败: Not Found`
**解决方案**: 检查仓库名、用户名是否正确，确认文件存在

## 扩展建议

### 生产环境优化

1. 使用自建后端代理GitHub API调用，避免Token暴露
2. 添加文件上传进度指示
3. 实现版本历史管理
4. 添加文件锁定机制防止并发编辑冲突

### 功能增强

1. 实时协作编辑（需要企业版WPS）
2. 更多文件格式支持
3. 个性化编辑器配置
4. 文件权限管理

## 相关资源

- [WPS WebOffice开放平台](https://solution.wps.cn/)
- [WPS JSSDK文档](https://solution.wps.cn/docs/log/jssdk.html)
- [GitHub Contents API](https://docs.github.com/en/rest/repos/contents)
- [GitHub Personal Access Tokens](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/creating-a-personal-access-token)