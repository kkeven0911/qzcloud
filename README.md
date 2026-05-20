# 学智云盘 (XueZhi Cloud Drive)

学智云盘是一个现代化的云存储和文件管理平台，专为教育场景设计，提供安全、便捷的文件存储、共享和协作功能。

## 主要特性

- ✅ 用户认证与权限管理
- ✅ 文件上传、下载和管理
- ✅ 多格式文档在线预览
- ✅ WPS在线编辑集成
- ✅ 文件分享与协作
- ✅ 课程资源管理
- ✅ 系统配置与管理

## 技术栈

- **前端框架**: React 18 + TypeScript
- **构建工具**: Vite
- **UI库**: Ant Design 5
- **状态管理**: Zustand + TanStack Query
- **样式**: Tailwind CSS
- **路由**: React Router DOM
- **HTTP客户端**: Axios

## 新增功能：WPS与GitHub集成

系统现已集成WPS Web Office在线编辑器，支持用户在浏览器中直接编辑Office文档，并将修改后的内容保存回GitHub仓库。

### 配置WPS与GitHub集成

1. 创建GitHub仓库（如：`file-storage`）
2. 启用GitHub Pages功能
3. 生成GitHub Personal Access Token（需要repo权限）
4. 在项目根目录创建`.env`文件并配置：

```env
VITE_GITHUB_TOKEN=your_github_token_here
VITE_GITHUB_OWNER=your_github_username
VITE_GITHUB_REPO=file-storage
```

5. 修改 `src/config/fileStorage.ts` 中的GitHub用户名和仓库名

### 使用方法

1. 在文件管理页面双击Word/Excel/PPT文件
2. 系统自动加载WPS编辑器
3. 编辑完成后点击"保存"按钮
4. 文件将保存回GitHub仓库

## 安装与运行

### 环境要求

- Node.js >= 16.x
- npm 或 yarn

### 安装步骤

1. 克隆项目
   ```bash
   git clone <repository-url>
   cd xueZhiCloudDrive
   ```

2. 安装依赖
   ```bash
   npm install
   ```

3. 启动开发服务器
   ```bash
   npm run dev
   ```

4. 访问 http://localhost:3000

## 构建与部署

```bash
# 构建生产版本
npm run build

# 预览构建结果
npm run preview
```

## 项目结构

```
src/
├── components/     # 通用组件
├── pages/         # 页面组件
├── services/      # API服务
├── store/         # 状态管理
├── types/         # 类型定义
├── utils/         # 工具函数
└── config/        # 配置文件
```

## 功能模块

- **用户管理**: 登录、权限控制
- **文件管理**: 上传、下载、预览、编辑
- **课程管理**: 课程资源关联
- **系统配置**: 参数设置、管理
- **分享功能**: 生成分享链接

## 开发说明

### 文件存储配置

系统支持多种文件存储后端，目前默认使用GitHub Pages作为存储后端。如需使用其他存储服务，可在 `src/config/fileStorage.ts` 中修改配置。

### 状态管理

使用Zustand进行全局状态管理，按功能模块划分store：

- authStore: 认证状态
- fileStore: 文件状态
- courseStore: 课程状态
- shareStore: 分享状态
- systemStore: 系统状态

## 贡献

欢迎提交Issue和Pull Request来改进项目。

## 许可证

MIT
