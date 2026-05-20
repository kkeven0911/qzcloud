# PDF文件仅预览不可编辑功能实现

## 📋 需求描述

**用户要求**: PDF文件仅预览不可编辑

**背景**: 
- 当前系统支持多种文件格式(Word、Excel、PPT、PDF、视频、图片)
- Word/Excel/PPT可以在线编辑
- PDF是只读格式,不应该提供编辑功能
- 需要隐藏"编辑"Tab和"保存"按钮

---

## ✅ 实现方案

### 核心思路

根据文件类型动态显示/隐藏编辑功能:
- **可编辑**: Word(.doc/.docx)、Excel(.xls/.xlsx)、PPT(.ppt/.pptx)
- **仅预览**: PDF、视频、图片、未知类型

---

## 🔧 代码实现

### 1. **添加isEditable判断函数**

**文件**: `src/pages/FileEditor.tsx`

```typescript
// 判断文件是否可编辑
const isEditable = () => {
  // PDF 和视频、图片不可编辑
  return !['pdf', 'video', 'image', 'unknown'].includes(fileType)
}
```

**逻辑说明**:
- `fileType` 是在组件初始化时通过 `detectFileType()` 设置的
- 如果文件类型是 `pdf`、`video`、`image`、`unknown`,返回 `false`
- 其他类型(word、excel、ppt)返回 `true`

---

### 2. **动态显示"编辑"Tab**

**修改前** ❌
```typescript
const tabItems = [
  {
    key: 'preview',
    label: '预览',
    children: <DocumentViewer ... />
  },
  {
    key: 'edit',  // ← 所有文件都显示编辑Tab
    label: '编辑',
    children: <Editor ... />
  },
  {
    key: 'history',
    label: '版本历史',
    children: <History ... />
  }
]
```

**修改后** ✅
```typescript
const tabItems = [
  {
    key: 'preview',
    label: '预览',
    children: <DocumentViewer ... />
  },
  // 只有可编辑的文件类型才显示"编辑"Tab
  ...(isEditable() ? [{
    key: 'edit',
    label: '编辑',
    children: <Editor ... />
  }] : []),
  {
    key: 'history',
    label: '版本历史',
    children: <History ... />
  }
]
```

**技术细节**:
- 使用数组展开运算符 `...` 条件性添加元素
- 如果 `isEditable()` 返回 `true`,添加编辑Tab
- 如果返回 `false`,添加空数组 `[]`(不显示)

---

### 3. **动态显示"保存"按钮**

**修改前** ❌
```tsx
<Space>
  <Button icon={<ShareAltOutlined />} onClick={handleShare}>
    分享
  </Button>
  <Button  // ← 所有文件都显示保存按钮
    type="primary"
    icon={<SaveOutlined />}
    onClick={handleSave}
    loading={saving}
  >
    保存
  </Button>
</Space>
```

**修改后** ✅
```tsx
<Space>
  <Button icon={<ShareAltOutlined />} onClick={handleShare}>
    分享
  </Button>
  {/* PDF、视频、图片不可编辑，隐藏保存按钮 */}
  {isEditable() && (
    <Button
      type="primary"
      icon={<SaveOutlined />}
      onClick={handleSave}
      loading={saving}
    >
      保存
    </Button>
  )}
</Space>
```

**技术细节**:
- 使用条件渲染 `{isEditable() && <Button>}`
- 如果 `isEditable()` 为 `true`,渲染保存按钮
- 如果为 `false`,不渲染(完全隐藏)

---

## 📊 文件类型与功能对照表

| 文件类型 | 扩展名 | 预览 | 编辑 | 保存 | 版本历史 |
|---------|--------|------|------|------|---------|
| **Word** | .doc, .docx | ✅ | ✅ | ✅ | ✅ |
| **Excel** | .xls, .xlsx | ✅ | ✅ | ✅ | ✅ |
| **PPT** | .ppt, .pptx | ✅ | ✅ | ✅ | ✅ |
| **PDF** | .pdf | ✅ | ❌ | ❌ | ✅ |
| **视频** | .mp4, .avi等 | ✅ | ❌ | ❌ | ✅ |
| **图片** | .jpg, .png等 | ✅ | ❌ | ❌ | ✅ |
| **未知** | 其他 | ✅ | ❌ | ❌ | ✅ |

---

## 🧪 测试步骤

### 测试1: PDF文件预览

1. 打开 http://localhost:3000
2. 进入"文件管理"
3. 双击一个 `.pdf` 文件

**预期结果**:
- ✅ 只显示"预览"和"版本历史"两个Tab
- ✅ 顶部工具栏只显示"返回"、"分享"按钮
- ✅ **不显示"编辑"Tab**
- ✅ **不显示"保存"按钮**
- ✅ PDF正常预览,全屏显示

---

### 测试2: Word文件编辑

1. 双击一个 `.docx` 文件

**预期结果**:
- ✅ 显示"预览"、"编辑"、"版本历史"三个Tab
- ✅ 顶部工具栏显示"返回"、"分享"、"保存"按钮
- ✅ 可以切换到"编辑"Tab
- ✅ 可以点击"保存"按钮

---

### 测试3: 视频文件预览

1. 双击一个 `.mp4` 文件

**预期结果**:
- ✅ 只显示"预览"和"版本历史"两个Tab
- ✅ 不显示"编辑"Tab
- ✅ 不显示"保存"按钮
- ✅ 视频正常播放

---

### 测试4: 图片文件预览

1. 双击一个 `.jpg` 文件

**预期结果**:
- ✅ 只显示"预览"和"版本历史"两个Tab
- ✅ 不显示"编辑"Tab
- ✅ 不显示"保存"按钮
- ✅ 图片正常显示

---

## 🎯 用户体验优化

### 1. **清晰的视觉反馈**

**PDF文件**:
```
┌─────────────────────────────────────┐
│ [←返回]  教学大纲.pdf    [分享]     │  ← 无保存按钮
├─────────────────────────────────────┤
│ 预览 | 版本历史                      │  ← 无编辑Tab
├─────────────────────────────────────┤
│                                     │
│   PDF 预览内容                       │
│                                     │
└─────────────────────────────────────┘
```

**Word文件**:
```
┌─────────────────────────────────────┐
│ [←返回]  教案.docx    [分享][保存]   │  ← 有保存按钮
├─────────────────────────────────────┤
│ 预览 | 编辑 | 版本历史               │  ← 有编辑Tab
├─────────────────────────────────────┤
│                                     │
│   文档内容                           │
│                                     │
└─────────────────────────────────────┘
```

### 2. **防止误操作**

- PDF文件用户无法点击"编辑",避免困惑
- 没有保存按钮,用户不会尝试保存只读文件
- Tab标签清晰,用户知道哪些功能可用

---

## 🔍 技术细节

### 1. **为什么用数组展开而不是if语句?**

**方案A: if语句** ❌
```typescript
const tabItems = [
  { key: 'preview', ... }
]

if (isEditable()) {
  tabItems.push({ key: 'edit', ... })
}

tabItems.push({ key: 'history', ... })
```

**问题**: 
- 代码分散,不易维护
- 需要多次push,可读性差

**方案B: 数组展开** ✅
```typescript
const tabItems = [
  { key: 'preview', ... },
  ...(isEditable() ? [{ key: 'edit', ... }] : []),
  { key: 'history', ... }
]
```

**优势**:
- 代码集中,一目了然
- 声明式写法,更易理解
- 函数式编程风格

---

### 2. **条件渲染的两种方式**

**方式1: && 运算符**
```tsx
{isEditable() && <Button>保存</Button>}
```

**适用场景**: 
- 单个元素的条件渲染
- 简单布尔判断

**方式2: 三元运算符**
```tsx
{isEditable() ? <Button>保存</Button> : null}
```

**适用场景**:
- 需要else分支
- 更复杂的条件

**本例选择**: 
- Tab列表: 使用数组展开(多个元素)
- 保存按钮: 使用 && (单个元素)

---

### 3. **fileType的来源**

```typescript
// 1. 组件状态
const [fileType, setFileType] = useState<'word' | 'ppt' | 'excel' | 'pdf' | 'video' | 'image' | 'unknown'>('unknown')

// 2. 初始化时检测
useEffect(() => {
  const nameFromQuery = params.get('name')
  if (nameFromQuery) {
    detectFileType(nameFromQuery)  // ← 设置fileType
  }
}, [fileId, location.search])

// 3. 检测函数
const detectFileType = (filename: string) => {
  const ext = filename.split('.').pop()?.toLowerCase()
  switch (ext) {
    case 'doc':
    case 'docx':
      setFileType('word')
      break
    case 'pdf':
      setFileType('pdf')
      break
    // ...
  }
}
```

**流程**:
1. 从URL获取文件名
2. 提取扩展名
3. 根据扩展名设置fileType
4. isEditable()根据fileType判断

---

## 🚀 进一步优化建议

### 优化1: 添加提示文本

**场景**: 用户尝试编辑PDF时

**改进**:
```tsx
{!isEditable() && fileType === 'pdf' && (
  <Alert
    message="PDF文件仅支持预览"
    description="PDF是只读格式,不支持在线编辑。如需修改,请下载后使用专业软件编辑。"
    type="info"
    showIcon
    className="mb-4"
  />
)}
```

### 优化2: 禁用而非隐藏

**场景**: 保留Tab但禁用,给用户明确反馈

```tsx
<Tabs>
  <TabPane tab="预览" key="preview">...</TabPane>
  <TabPane 
    tab="编辑" 
    key="edit"
    disabled={!isEditable()}  // ← 禁用但不隐藏
  >
    {!isEditable() ? (
      <Alert message="此文件类型不支持编辑" type="warning" />
    ) : (
      <Editor ... />
    )}
  </TabPane>
</Tabs>
```

**优势**:
- 用户知道有编辑功能,只是当前文件不支持
- 更明确的反馈

**劣势**:
- 占用UI空间
- 可能引起困惑

**当前选择**: 直接隐藏(更简洁)

---

### 优化3: 配置文件驱动

**场景**: 未来可能支持更多文件类型

```typescript
// 配置文件
const FILE_TYPE_CONFIG = {
  word: { editable: true, extensions: ['doc', 'docx'] },
  excel: { editable: true, extensions: ['xls', 'xlsx'] },
  ppt: { editable: true, extensions: ['ppt', 'pptx'] },
  pdf: { editable: false, extensions: ['pdf'] },
  video: { editable: false, extensions: ['mp4', 'avi', 'mov'] },
  image: { editable: false, extensions: ['jpg', 'png', 'gif'] },
}

// 判断函数
const isEditable = () => {
  const config = FILE_TYPE_CONFIG[fileType]
  return config?.editable || false
}
```

**优势**:
- 易于扩展
- 配置集中管理
- 可添加更多属性(如supportedViewers等)

---

## 📝 总结

✅ **已完成**:
- 添加 `isEditable()` 判断函数
- 动态显示/隐藏"编辑"Tab
- 动态显示/隐藏"保存"按钮
- PDF/视频/图片仅预览,不可编辑
- Word/Excel/PPT可预览和编辑

✅ **效果**:
- PDF文件界面简洁,只显示必要功能
- 用户不会尝试编辑只读文件
- 不同文件类型的功能边界清晰

✅ **兼容性**:
- ✅ 所有文件类型正常工作
- ✅ 不影响现有功能
- ✅ 响应式布局保持完整

---

## 🔗 相关文档

- [PDF全屏显示优化](./PDF_FULLSCREEN_OPTIMIZATION.md)
- [微软Office Online Viewer集成](./OFFICE_ONLINE_VIEWER_INTEGRATION.md)
- [文件上传和预览问题修复](./FIX_UPLOAD_AND_PREVIEW.md)
