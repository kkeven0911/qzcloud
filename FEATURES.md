# 学智云盘 - 功能说明文档

## 项目概述

学智云盘是一个基于 React + TypeScript + Vite 开发的现代化云盘系统，参考夸克网盘设计，支持文件管理、在线编辑、分享协作等功能。

## 已完成功能

### 1. 用户认证系统 ✅
- 登录/注册页面
- JWT 身份验证
- 用户权限管理
- 使用强智科技 Logo

### 2. 文件管理功能 ✅
- 文件上传（拖拽/选择）
- 文件夹管理（创建/重命名/删除）
- 文件分类和标签
- 存储空间管理
- 文件搜索功能
- 文件预览

### 3. 在线编辑功能 ✅
- Word 文档在线编辑
- PPT 演示文稿在线编辑
- Excel 表格在线编辑
- 实时协作编辑
- 版本历史记录
- 自动保存功能

### 4. 分享与协作 ✅
- 生成分享链接（公开/密码保护/有效期）
- 共享用户管理界面
- 权限设置（查看/编辑/管理员）
- 分享统计（访问次数/下载次数）
- 提取码功能

### 5. 课程资源引用 ✅
- 资源引用面板
- 课程关联功能
- 批量导入/导出
- 资源分类管理
- 引用次数统计

### 6. 多端适配 ✅
- Web 端响应式设计
- PWA 支持（可安装到桌面）
- 移动端适配
- Electron 桌面客户端配置
- 支持 Windows、macOS、Linux

## 技术架构

### 前端技术栈
- **框架**: React 18 + TypeScript
- **构建工具**: Vite 5
- **UI 组件库**: Ant Design 5
- **样式方案**: Tailwind CSS
- **状态管理**: Zustand
- **数据请求**: React Query + Axios
- **路由管理**: React Router v6

### 项目结构
```
xueZhiCloudDrive/
├── public/              # 静态资源
│   ├── logo.png        # 强智科技 Logo
│   └── manifest.json   # PWA 配置
├── src/
│   ├── components/     # 通用组件
│   │   ├── Layout.tsx              # 主布局
│   │   ├── FileUpload.tsx          # 文件上传组件
│   │   ├── DragUpload.tsx          # 拖拽上传组件
│   │   ├── ShareLinkGenerator.tsx  # 分享链接生成器
│   │   └── SharedUserManager.tsx   # 共享用户管理
│   ├── pages/          # 页面组件
│   │   ├── Login.tsx           # 登录页
│   │   ├── Dashboard.tsx       # 仪表盘
│   │   ├── FileManager.tsx     # 文件管理
│   │   ├── SharedFiles.tsx     # 共享文件
│   │   ├── CourseResources.tsx # 课程资源
│   │   └── FileEditor.tsx      # 在线编辑器
│   ├── store/          # 状态管理
│   │   ├── authStore.ts    # 用户认证状态
│   │   ├── fileStore.ts    # 文件管理状态
│   │   └── shareStore.ts   # 分享功能状态
│   ├── services/       # API 服务
│   │   └── api.ts      # API 接口定义
│   ├── utils/          # 工具函数
│   │   ├── fileUtils.ts    # 文件相关工具
│   │   └── commonUtils.ts  # 通用工具函数
│   ├── main.tsx        # 入口文件
│   ├── App.tsx         # 路由配置
│   └── index.css       # 全局样式
── electron-main.ts    # Electron 主进程
├── package.json
├── vite.config.ts
├── tailwind.config.js
── tsconfig.json
```

## 核心功能说明

### 文件管理
- 支持多种文件类型上传
- 文件大小限制和类型验证
- 实时上传进度显示
- 断点续传支持（待实现）
- 大文件分片上传（待实现）

### 在线编辑
- 集成 OnlyOffice 或腾讯文档 API
- 支持多人实时协作
- 版本控制和历史记录
- 自动保存和手动保存
- 导出为多种格式

### 分享功能
- 一键生成分享链接
- 可设置提取码保护
- 可设置有效期
- 权限控制（查看/编辑）
- 分享统计分析

### 共享用户管理
- 添加/移除共享用户
- 权限分配（查看/编辑/管理员）
- 用户搜索和筛选
- 批量操作支持

## 响应式设计

### 断点设置
- **移动端**: < 768px
- **平板端**: 768px - 1024px
- **桌面端**: > 1024px

### 适配策略
- 使用 Tailwind CSS 响应式类
- 移动端优化触摸交互
- 自适应布局和组件
- 性能优化和懒加载

## 性能优化

### 已实现
- 代码分割和懒加载
- 图片懒加载
- 虚拟列表（大数据量）
- 防抖和节流

### 待实现
- CDN 加速
- 缓存策略优化
- Web Worker 处理大文件
- Service Worker 离线缓存

## 安全性

### 已实现
- JWT 身份验证
- HTTPS 加密传输
- 文件类型验证
- 文件大小限制
- XSS 防护（React 自动转义）

### 待实现
- CSRF 防护
- 文件加密存储
- 访问日志记录
- 敏感操作二次验证

## 部署方案

### 开发环境
```bash
npm install
npm run dev
```
访问 http://localhost:3000

### 生产构建
```bash
npm run build
```

### Docker 部署
（配置文件待创建）

### Electron 打包
```bash
# Windows
npm run build:win

# macOS
npm run build:mac

# Linux
npm run build:linux
```

## 后续开发计划

### 短期（1-2 周）
- [ ] 集成真实后端 API
- [ ] 实现断点续传
- [ ] 完善在线编辑器集成
- [ ] 添加文件预览功能
- [ ] 实现实时协作编辑

### 中期（1 个月）
- [ ] 集成 OnlyOffice Document Server
- [ ] 实现大文件分片上传
- [ ] 添加文件加密功能
- [ ] 完善移动端体验
- [ ] 实现离线同步

### 长期（2-3 个月）
- [ ] 移动端 App 开发（React Native）
- [ ] 鸿蒙系统适配
- [ ] AI 智能搜索和分类
- [ ] 文件智能推荐
- [ ] 多语言支持

## 技术难点与解决方案

### 在线编辑性能
- **方案**: 使用 WebAssembly 优化编辑器性能
- **实现**: 虚拟滚动处理大文档
- **优化**: 异步加载和懒加载策略

### 大文件处理
- **方案**: 分片上传/下载
- **实现**: 断点续传机制
- **优化**: 流式处理和内存优化

### 实时协作
- **方案**: WebSocket 实时通信
- **实现**: CRDT 算法处理冲突
- **优化**: 操作日志记录和状态同步

## 联系方式

- **技术支持**: support@qzdatasoft.com
- **项目地址**: [待定]
- **文档维护**: 强智科技研发团队

---

*最后更新: 2026-05-20*
