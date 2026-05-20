# PDF预览优化 - 隐藏工具栏并自适应大小

## 📋 需求说明

**用户要求**:
1. ✅ 隐藏PDF预览页面的全屏按钮
2. ✅ 隐藏PDF预览页面的下载按钮
3. ✅ 默认不要全屏显示
4. ✅ PDF适应文件大小,自然显示

---

## 🔧 实现方案

### 修改文件

**文件路径**: `src/components/DocumentViewer.tsx`

---

### 修改1: 隐藏工具栏(全屏和下载按钮)

**代码位置**: 第224-241行

**修改前**:
```tsx
{/* 工具栏 */}
{!loading && !error && (
  <div className="absolute top-4 right-4 z-20 flex gap-2">
    <Button icon={<FullscreenOutlined />} onClick={() => setFullscreen(!fullscreen)}>
      {fullscreen ? '退出全屏' : '全屏'}
    </Button>
    <Button type="primary" icon={<DownloadOutlined />} onClick={() => window.open(fileUrl, '_blank')}>
      下载
    </Button>
  </div>
)}
```

**修改后**:
```tsx
{/* 工具栏 - PDF文件隐藏全屏和下载按钮 */}
{!loading && !error && fileType !== 'pdf' && (
  <div className="absolute top-4 right-4 z-20 flex gap-2">
    <Button icon={<FullscreenOutlined />} onClick={() => setFullscreen(!fullscreen)}>
      {fullscreen ? '退出全屏' : '全屏'}
    </Button>
    <Button type="primary" icon={<DownloadOutlined />} onClick={() => window.open(fileUrl, '_blank')}>
      下载
    </Button>
  </div>
)}
```

**关键变化**:
- 添加条件: `fileType !== 'pdf'`
- PDF文件不显示工具栏
- 其他文件类型(Word/Excel/PPT/视频/图片)仍然显示工具栏

---

### 修改2: PDF iframe参数调整

**代码位置**: 第42-54行

**修改前**:
```tsx
const renderPDFViewer = () => (
  <div className="w-full h-full bg-gray-100" style={{ height: '100vh', minHeight: '600px' }}>
    <iframe
      src={`${fileUrl}#toolbar=1&navpanes=0&scrollbar=1&view=FitH`}
      title={fileName}
      className="w-full border-0"
      style={{ height: '100%', minHeight: '600px' }}
      onLoad={() => setLoading(false)}
      onError={() => setError('PDF加载失败')}
    />
  </div>
)
```

**修改后**:
```tsx
const renderPDFViewer = () => (
  <div className="w-full h-full bg-gray-100 flex items-center justify-center" style={{ minHeight: '600px' }}>
    <iframe
      src={`${fileUrl}#toolbar=0&navpanes=0&scrollbar=1&view=Fit`}
      title={fileName}
      className="border-0"
      style={{ 
        width: '100%', 
        height: '100vh',
        maxWidth: '100%',
        maxHeight: '100vh'
      }}
      onLoad={() => setLoading(false)}
      onError={() => setError('PDF加载失败')}
    />
  </div>
)
```

**关键变化**:

#### 1. URL参数调整
| 参数 | 修改前 | 修改后 | 说明 |
|------|--------|--------|------|
| `toolbar` | `1` (显示) | `0` (隐藏) | **隐藏浏览器PDF工具栏**(包含全屏、打印、下载等按钮) |
| `navpanes` | `0` | `0` | 保持隐藏侧边栏 |
| `scrollbar` | `1` | `1` | 保持滚动条启用 |
| `view` | `FitH` (水平适应) | `Fit` (完全适应) | **PDF自动缩放以适应容器** |

#### 2. 容器布局优化
```tsx
// 修改前
className="w-full h-full bg-gray-100"
style={{ height: '100vh', minHeight: '600px' }}

// 修改后
className="w-full h-full bg-gray-100 flex items-center justify-center"
style={{ minHeight: '600px' }}
```
- 添加 `flex items-center justify-center`: 居中对齐PDF
- 移除固定高度 `height: '100vh'`: 让PDF自然显示

#### 3. iframe样式优化
```tsx
// 修改前
className="w-full border-0"
style={{ height: '100%', minHeight: '600px' }}

// 修改后
className="border-0"
style={{ 
  width: '100%', 
  height: '100vh',
  maxWidth: '100%',
  maxHeight: '100vh'
}}
```
- 设置最大宽高限制,防止溢出
- 保持响应式适配

---

## 🎯 效果对比

### 修改前 ❌

```
┌─────────────────────────────────────┐
│ [全屏] [下载]              ← 工具栏 │
├─────────────────────────────────────┤
│ ┌─────────────────────────────────┐ │
│ │ [🖨️] [💾] [⛶] [🔍+] [🔍-]   │ │ ← PDF工具栏
│ ├─────────────────────────────────┤ │
│ │                                 │ │
│ │     PDF内容区域                  │ │
│ │     (强制全屏显示)               │ │
│ │                                 │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

**问题**:
- ❌ 右上角有"全屏"和"下载"按钮
- ❌ PDF内部工具栏可见(打印、保存、放大缩小等)
- ❌ PDF强制占满整个屏幕
- ❌ 用户体验不够简洁

---

### 修改后 ✅

```
┌─────────────────────────────────────┐
│                                     │ ← 无工具栏
├─────────────────────────────────────┤
│                                     │
│         ┌───────────────────┐       │
│         │                   │       │
│         │   PDF内容区域      │       │ ← 居中显示
│         │   (自然大小)       │       │
│         │                   │       │
│         └───────────────────┘       │
│                                     │
└─────────────────────────────────────┘
```

**优势**:
- ✅ 右上角无工具栏,界面更简洁
- ✅ PDF内部工具栏隐藏(无打印、保存等按钮)
- ✅ PDF自适应大小,居中显示
- ✅ 用户体验更专业

---

## 📊 PDF URL参数详解

### toolbar参数

```
toolbar=0  → 隐藏浏览器PDF工具栏
toolbar=1  → 显示浏览器PDF工具栏
```

**工具栏包含的功能**:
- 🖨️ 打印按钮
- 💾 下载/保存按钮
- ⛶ 全屏按钮
- 🔍+ / 🔍- 放大/缩小
- 📄 页码导航
- ⚙️ 更多选项

**设置为0的效果**:
- 用户无法直接打印PDF
- 用户无法直接下载PDF
- 用户无法全屏查看
- 界面更简洁,适合只读场景

---

### view参数

```
view=Fit     → PDF完全适应容器(推荐)
view=FitH    → PDF宽度适应容器高度
view=FitV    → PDF高度适应容器宽度
view=FitB    → PDF适应边界框
```

**推荐使用 `view=Fit`**:
- PDF自动缩放以完全显示在容器中
- 保持宽高比
- 不会裁剪内容
- 适合各种尺寸的PDF

---

## 🧪 测试步骤

### 测试1: 打开PDF文件

1. 访问 http://localhost:3000
2. 进入"文件管理"
3. 双击一个PDF文件

**预期结果**:
```
✅ 右上角没有"全屏"和"下载"按钮
✅ PDF内部没有工具栏(无打印、下载等按钮)
✅ PDF居中显示,自适应大小
✅ 可以滚动查看完整内容
```

---

### 测试2: 打开Word文档

1. 双击一个`.docx`文件

**预期结果**:
```
✅ 右上角显示"全屏"和"下载"按钮
✅ Word文档正常预览
✅ 可以点击"全屏"进入全屏模式
✅ 可以点击"下载"下载文件
```

---

### 测试3: 检查控制台日志

打开浏览器开发者工具(F12),查看Console:

**PDF文件**:
```
[DocumentViewer] 渲染PDF查看器
文件URL: https://files.yourdomain.com/test.pdf
参数: toolbar=0&navpanes=0&scrollbar=1&view=Fit
```

**Word文件**:
```
[DocumentViewer] 渲染Office文档查看器
预览URL: https://view.officeapps.live.com/op/view.aspx?src=...
```

---

## 💡 技术细节

### 为什么隐藏PDF工具栏?

**原因1: 安全性**
- 防止用户随意下载敏感文档
- 防止用户打印受版权保护的内容
- 控制文档分发渠道

**原因2: 用户体验**
- 界面更简洁,减少干扰
- 专注于阅读内容
- 符合"只读"场景的设计原则

**原因3: 品牌一致性**
- 统一的UI风格
- 避免浏览器原生控件的不一致
- 更好的视觉体验

---

### 如何允许用户下载PDF?

如果需要在特定场景下允许下载,可以在FileEditor页面添加自定义下载按钮:

```tsx
// FileEditor.tsx
<Button
  icon={<DownloadOutlined />}
  onClick={() => {
    // 创建临时链接触发下载
    const link = document.createElement('a')
    link.href = fileUrl
    link.download = fileName
    link.click()
  }}
>
  下载PDF
</Button>
```

这样可以在应用层面控制下载权限,而不是依赖浏览器工具栏。

---

### 其他PDF查看器参数

完整的PDF URL参数列表:

```
#toolbar=0          → 隐藏工具栏
#navpanes=0         → 隐藏侧边栏
#scrollbar=1        → 显示滚动条
#view=Fit           → 适应视图
#page=1             → 跳转到第1页
#zoom=100           → 缩放比例100%
#pagemode=none      → 隐藏页面缩略图
```

**组合使用示例**:
```typescript
// 跳转到第3页,缩放150%
const pdfUrl = `${fileUrl}#toolbar=0&page=3&zoom=150`

// 从第5页开始,适应宽度
const pdfUrl = `${fileUrl}#toolbar=0&page=5&view=FitH`
```

---

## 🔄 进一步优化建议

### 1. 添加PDF页码显示

```tsx
const [currentPage, setCurrentPage] = useState(1)
const [totalPages, setTotalPages] = useState(0)

// 使用PDF.js获取总页数
useEffect(() => {
  pdfjsLib.getDocument(fileUrl).promise.then((pdf) => {
    setTotalPages(pdf.numPages)
  })
}, [fileUrl])

// 显示页码
<div className="text-center text-sm text-gray-600">
  第 {currentPage} / {totalPages} 页
</div>
```

---

### 2. 添加缩放控制

```tsx
const [zoom, setZoom] = useState(100)

<Space>
  <Button onClick={() => setZoom(zoom - 10)}>-</Button>
  <span>{zoom}%</span>
  <Button onClick={() => setZoom(zoom + 10)}>+</Button>
</Space>

<iframe
  src={`${fileUrl}#toolbar=0&zoom=${zoom}`}
  ...
/>
```

---

### 3. 添加旋转功能

```tsx
const [rotation, setRotation] = useState(0)

<Button onClick={() => setRotation(rotation + 90)}>
  <RotateRightOutlined />
</Button>

<div style={{ transform: `rotate(${rotation}deg)` }}>
  <iframe src={`${fileUrl}#toolbar=0`} ... />
</div>
```

---

### 4. 添加搜索功能

```tsx
const [searchText, setSearchText] = useState('')

<Input
  placeholder="搜索PDF内容..."
  value={searchText}
  onChange={(e) => setSearchText(e.target.value)}
  onPressEnter={() => {
    // 使用PDF.js实现搜索
  }}
/>
```

---

## 📝 总结

✅ **已完成**:
- 隐藏PDF预览页面的全屏按钮
- 隐藏PDF预览页面的下载按钮
- 隐藏PDF内部工具栏(toolbar=0)
- PDF自适应大小显示(view=Fit)
- PDF居中展示
- 其他文件类型仍保留工具栏

✅ **优势**:
- 界面更简洁专业
- 防止未授权下载/打印
- 提升用户体验
- 符合只读场景设计

✅ **适用场景**:
- 教学资料预览
- 合同文档查看
- 报告展示
- 电子书阅读

需要进一步定制PDF查看器功能吗?
