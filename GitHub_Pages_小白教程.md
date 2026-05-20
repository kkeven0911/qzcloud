# 🎓 GitHub Pages 文件存储小白教程

> **适用人群**: 完全没有GitHub经验的新手  
> **预计时间**: 20-30分钟  
> **难度等级**: ⭐ (超级简单)  
> **费用**: 完全免费 ✅

---

## 📋 什么是GitHub Pages?

**简单来说**:
- GitHub Pages是GitHub提供的**免费静态网站托管服务**
- 你可以把文件上传到GitHub
- GitHub会给你一个**免费的HTTPS网址**
- 这个网址可以被Microsoft Office Online Viewer访问
- **完全免费**,无需信用卡!

**优势**:
- ✅ 自动HTTPS(绿色锁图标)
- ✅ 全球CDN加速
- ✅ 稳定可靠(GitHub背书)
- ✅ 支持Office文档在线预览
- ✅ 每月100GB流量(个人用户完全够用)

---

## 🚀 开始之前:准备工作

### 你需要准备:

1. ✅ **一个GitHub账号**
   - 如果没有,先注册: https://github.com/signup
   - 注册完全免费
   - 只需要邮箱和密码

2. ✅ **要上传的文件**
   - Word文档(.docx)
   - Excel表格(.xlsx)
   - PPT演示文稿(.pptx)
   - PDF文件(.pdf)
   - 图片、视频等

3. ✅ **电脑上的浏览器**
   - Chrome/Edge/Firefox都可以

---

## 📖 完整步骤(共7步)

### 第1步: 注册GitHub账号(如果已有,跳过)

1. **打开GitHub官网**:
   ```
   https://github.com/signup
   ```

2. **填写注册信息**:
   - Email address: 你的邮箱
   - Password: 设置密码(至少8位)
   - Username: 用户名(例如: zhangsan2024)
   - 点击"Create account"

3. **验证邮箱**:
   - 登录你的邮箱
   - 找到GitHub发的验证邮件
   - 点击验证链接

4. **完成!** ✅

---

### 第2步: 创建一个新的仓库(Repository)

**仓库是什么?**
- 就像一个文件夹,用来存放你的文件
- 每个仓库都有一个唯一的网址

**操作步骤**:

1. **登录GitHub**:
   ```
   https://github.com/login
   ```

2. **点击右上角的 "+" 号**:
   - 在页面右上角找到 "+" 图标
   - 点击它
   - 选择 "New repository"

3. **填写仓库信息**:
   
   **Repository name**(仓库名称):
   ```
   file-storage
   ```
   (可以改成你喜欢的名字,比如: my-files, documents等)

   **Description**(描述,可选):
   ```
   我的文件存储空间
   ```

   **Public/Private**(公开/私有):
   - ✅ 选择 **Public**(公开)
   - 注意: Public才能使用免费的GitHub Pages

   **Initialize this repository with**:
   - ✅ 勾选 "Add a README file"
   
4. **点击 "Create repository"**

5. **完成!** ✅

现在你有了一个仓库,网址类似:
```
https://github.com/你的用户名/file-storage
```

---

### 第3步: 启用GitHub Pages功能

**这一步很重要!** 启用后,GitHub会给你的仓库分配一个网址。

**操作步骤**:

1. **进入仓库设置**:
   - 在你的仓库页面
   - 点击顶部的 **"Settings"** 标签

2. **找到Pages设置**:
   - 在左侧菜单中,向下滚动
   - 找到 **"Pages"** (在Code and automation部分)
   - 点击它

3. **配置Pages**:
   
   **Source**(来源):
   - 保持默认: "Deploy from a branch"
   
   **Branch**(分支):
   - 下拉选择: **main** (或master)
   - 文件夹选择: **/(root)**
   
4. **点击 "Save"**

5. **等待部署**:
   - 页面顶部会显示: "Your site is ready to be published..."
   - 等待1-2分钟
   - 刷新页面

6. **查看你的网址**:
   
   部署成功后,你会看到:
   ```
   Your site is live at https://你的用户名.github.io/file-storage/
   ```
   
   **复制这个网址!** 这就是你的文件存储地址! ✅

---

### 第4步: 上传文件到仓库

现在可以把文件上传到你的仓库了!

#### 方法A: 通过网页上传(最简单,推荐新手)

1. **进入仓库**:
   ```
   https://github.com/你的用户名/file-storage
   ```

2. **点击 "Add file"**:
   - 在文件列表上方
   - 点击 **"Add file"** 按钮
   - 选择 **"Upload files"**

3. **选择文件**:
   - 点击 "choose your files"
   - 或者直接把文件拖拽到页面
   - 可以选择多个文件

4. **填写提交信息**:
   - Commit message: `上传文件`
   - 或者写更详细的描述

5. **点击 "Commit changes"**:
   - 等待上传完成
   - 看到文件出现在列表中

6. **完成!** ✅

---

#### 方法B: 通过Git命令行上传(适合批量上传)

如果你熟悉命令行,可以用这种方式:

1. **安装Git**:
   - 下载: https://git-scm.com/downloads
   - 安装时全部选择默认选项

2. **克隆仓库**:
   ```bash
   git clone https://github.com/你的用户名/file-storage.git
   cd file-storage
   ```

3. **复制文件到仓库目录**:
   ```bash
   # 把文件复制到file-storage文件夹
   cp /path/to/your/document.docx .
   ```

4. **提交并推送**:
   ```bash
   git add .
   git commit -m "上传文件"
   git push
   ```

5. **完成!** ✅

---

### 第5步: 获取文件的公网URL

文件上传后,需要知道每个文件的访问地址。

**URL格式**:
```
https://你的用户名.github.io/file-storage/文件名
```

**示例**:

假设:
- 你的用户名: zhangsan2024
- 仓库名: file-storage
- 文件名: report.docx

**文件URL**:
```
https://zhangsan2024.github.io/file-storage/report.docx
```

**如何确认URL正确?**

1. **在浏览器中打开这个URL**
2. **预期结果**:
   - PDF文件: 直接在浏览器中显示
   - Word/Excel/PPT: 浏览器会下载文件
   - 图片: 直接显示
   - 视频: 直接播放

**如果看到404错误**:
- 检查文件名是否正确(包括扩展名)
- 检查大小写(URL区分大小写)
- 等待1-2分钟(GitHub Pages有缓存)

---

### 第6步: 测试Office文档在线预览

这是最关键的一步!测试Word/Excel/PPT能否在线预览。

#### 测试Word文档

1. **准备一个Word文档**:
   - 确保已上传到GitHub
   - 例如: `report.docx`

2. **构造Office Online URL**:
   
   **公式**:
   ```
   https://view.officeapps.live.com/op/view.aspx?src=你的文件URL
   ```
   
   **示例**:
   ```
   https://view.officeapps.live.com/op/view.aspx?src=https://zhangsan2024.github.io/file-storage/report.docx
   ```

3. **在浏览器中打开这个URL**

4. **预期结果**:
   - ✅ Word文档在浏览器中显示
   - ✅ 可以滚动查看
   - ✅ 界面简洁专业
   - ✅ 无需下载,无需安装Office

---

#### 测试Excel表格

```
https://view.officeapps.live.com/op/view.aspx?src=https://你的用户名.github.io/file-storage/data.xlsx
```

---

#### 测试PPT演示文稿

```
https://view.officeapps.live.com/op/view.aspx?src=https://你的用户名.github.io/file-storage/presentation.pptx
```

---

### 第7步: 集成到前端代码

现在把GitHub Pages集成到你的学智云盘项目中。

#### 步骤7.1: 创建配置文件

**文件**: `src/config/fileStorage.ts`

```typescript
/**
 * GitHub Pages 文件存储配置
 */

// 你的GitHub用户名
const GITHUB_USERNAME = '你的用户名'  // ← 修改这里

// 你的仓库名
const GITHUB_REPO = 'file-storage'  // ← 修改这里

export const FILE_STORAGE_CONFIG = {
  // GitHub Pages基础URL
  baseUrl: `https://${GITHUB_USERNAME}.github.io/${GITHUB_REPO}`,
  
  // 允许的文件类型
  allowedTypes: [
    '.pdf', '.doc', '.docx',
    '.xls', '.xlsx',
    '.ppt', '.pptx',
    '.mp4', '.avi', '.mov',
    '.jpg', '.jpeg', '.png', '.gif', '.webp'
  ],
};

/**
 * 生成文件的完整URL
 * @param filename 文件名(例如: report.docx)
 * @returns 完整的HTTPS URL
 */
export const getFileUrl = (filename: string): string => {
  return `${FILE_STORAGE_CONFIG.baseUrl}/${filename}`;
}

/**
 * 生成Office Online预览URL
 * @param filename 文件名
 * @returns Office Online预览URL
 */
export const getOfficePreviewUrl = (filename: string): string => {
  const fileUrl = getFileUrl(filename)
  return `https://view.officeapps.live.com/op/view.aspx?src=${encodeURIComponent(fileUrl)}`;
}
```

**记得修改**:
- `GITHUB_USERNAME`: 改成你的GitHub用户名
- `GITHUB_REPO`: 改成你的仓库名

---

#### 步骤7.2: 修改FileEditor组件

**文件**: `src/pages/FileEditor.tsx`

添加导入:
```typescript
import { getFileUrl, getOfficePreviewUrl } from '../config/fileStorage'
```

修改文件加载逻辑:

```typescript
useEffect(() => {
  if (fileName && fileName !== '未命名文档') {
    const loadFileUrl = async () => {
      try {
        // 优先使用GitHub Pages URL
        if (fileName) {
          const githubUrl = getFileUrl(fileName)
          setFileUrl(githubUrl)
          console.log('✅ 使用GitHub Pages URL:', githubUrl)
          return
        }
        
        // 降级:从fileStore获取
        const file = files.find(f => f.id === fileId)
        if (file?.publicUrl) {
          setFileUrl(file.publicUrl)
          console.log('✅ 使用公网URL:', file.publicUrl)
          return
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

#### 步骤7.3: 修改DocumentViewer组件

**文件**: `src/components/DocumentViewer.tsx`

Office文档预览已经配置好了,会自动使用Microsoft Office Online Viewer。

关键代码(应该已经有了):
```typescript
const getOfficePreviewUrl = (url: string) => {
  return `https://view.officeapps.live.com/op/view.aspx?src=${encodeURIComponent(url)}`
}
```

---

## ✅ 完整工作流程

```
用户上传文件
    ↓
手动上传到GitHub仓库
(或通过GitHub API自动上传)
    ↓
GitHub Pages自动生成HTTPS URL
https://username.github.io/repo/file.docx
    ↓
前端记录文件名
    ↓
用户点击"预览"
    ↓
FileEditor构造Office Online URL
https://view.officeapps.live.com/op/view.aspx?src=...
    ↓
✅ Microsoft Office Online预览
```

---

## 🧪 测试清单

完成部署后,逐项测试:

### 测试1: 访问GitHub Pages

```
浏览器打开: https://你的用户名.github.io/file-storage/
```

**预期**:
- ✅ 显示仓库文件列表
- ✅ 可以看到所有上传的文件

---

### 测试2: 直接访问文件

```
浏览器打开: https://你的用户名.github.io/file-storage/test.pdf
```

**预期**:
- ✅ PDF在浏览器中显示
- ✅ HTTPS绿色锁图标

---

### 测试3: Office文档预览

```
浏览器打开: https://view.officeapps.live.com/op/view.aspx?src=https://你的用户名.github.io/file-storage/test.docx
```

**预期**:
- ✅ Word文档在线显示
- ✅ 可以滚动查看
- ✅ 无需下载

---

### 测试4: 前端集成测试

1. **启动开发服务器**:
   ```bash
   npm run dev
   ```

2. **打开浏览器**:
   ```
   http://localhost:3000
   ```

3. **上传一个文件到GitHub**

4. **在前端输入文件名**

5. **点击预览**

6. **预期**:
   - ✅ 能正常预览PDF
   - ✅ 能正常预览Word/Excel/PPT

---

## 💡 实用技巧

### 技巧1: 组织文件结构

建议在仓库中创建文件夹:

```
file-storage/
├── documents/      # 文档
│   ├── report.docx
│   └── contract.pdf
├── spreadsheets/   # 表格
│   └── data.xlsx
├── presentations/  # 演示文稿
│   └── slides.pptx
└── images/         # 图片
    └── photo.jpg
```

**对应的URL**:
```
https://username.github.io/file-storage/documents/report.docx
```

---

### 技巧2: 批量上传文件

如果要上传很多文件:

1. **在电脑上整理好文件夹**
2. **压缩成ZIP**
3. **上传ZIP到GitHub**
4. **在GitHub网页上解压**(或使用工具)

或者使用Git命令行:
```bash
git add .
git commit -m "批量上传文件"
git push
```

---

### 技巧3: 删除文件

1. **进入GitHub仓库**
2. **点击要删除的文件**
3. **点击右上角的垃圾桶图标** 🗑️
4. **点击 "Commit changes"**

---

### 技巧4: 查看文件大小限制

**GitHub Pages限制**:
- 单个仓库: 最大1GB
- 单个文件: 最大100MB
- 每月流量: 100GB

**对于个人使用**:
- ✅ 完全够用
- 100GB流量 ≈ 10000次文件访问

---

### 技巧5: 更新文件

如果要替换文件:

1. **上传同名文件**
2. **覆盖旧文件**
3. **等待1-2分钟**(缓存刷新)

---

## ❓ 常见问题

### Q1: 为什么文件上传后访问404?

**原因**:
1. 文件名错误(大小写敏感)
2. GitHub Pages还在部署中
3. 路径错误

**解决方法**:
```bash
# 1. 检查文件名
ls -la  # 查看实际文件名

# 2. 等待2分钟再试

# 3. 检查URL是否正确
# 应该是: https://username.github.io/repo/filename
```

---

### Q2: Office Online预览显示空白?

**原因**:
1. URL编码问题
2. 文件不是真正的Office格式
3. 文件损坏

**解决方法**:
```typescript
// 确保使用encodeURIComponent
const url = `https://view.officeapps.live.com/op/view.aspx?src=${encodeURIComponent(fileUrl)}`
```

**测试文件是否有效**:
```
直接在浏览器打开: https://username.github.io/repo/file.docx
如果能下载,说明文件有效
```

---

### Q3: 如何保护私密文件?

**GitHub Pages是公开的**,任何人都可以访问。

**如果需要私密**:
1. 使用私有仓库 + GitHub API
2. 使用你的服务器(HTTP)
3. 使用付费对象存储(OSS/COS)

**建议**:
- 公开资料: 用GitHub Pages
- 私密资料: 用服务器或OSS

---

### Q4: 上传大文件很慢?

**优化方法**:
1. 压缩文件后再上传
2. 使用Git LFS(Large File Storage)
3. 分批上传

**Git LFS使用方法**:
```bash
# 安装Git LFS
git lfs install

# 跟踪大文件
git lfs track "*.pdf"
git lfs track "*.docx"

# 正常提交
git add .
git commit -m "Add large files"
git push
```

---

### Q5: 如何自定义域名?

如果你想用自己的域名(例如: files.yourdomain.com):

1. **购买域名**(阿里云/腾讯云)
2. **在GitHub Pages设置中添加自定义域名**
3. **配置DNS CNAME记录**

**详细步骤**:
- GitHub帮助文档: https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site

---

### Q6: GitHub Pages会过期吗?

**不会!** 
- GitHub Pages永久免费
- 只要你的账号活跃
- 仓库保持Public状态

---

## 📊 GitHub Pages vs 其他方案

| 特性 | GitHub Pages | 阿里云OSS | 自有服务器 |
|------|-------------|----------|-----------|
| **费用** | ✅ 免费 | 💰 按量付费 | 💰 服务器费用 |
| **HTTPS** | ✅ 自动 | ✅ 需配置 | ⚠️ 需配置 |
| **Office支持** | ✅ 支持 | ✅ 支持 | ❌ HTTP不支持 |
| **稳定性** | ✅ 极高 | ✅ 高 | ⚠️ 取决于服务器 |
| **易用性** | ✅ 简单 | ⭐⭐ 中等 | ⭐⭐⭐ 复杂 |
| **私密性** | ❌ 公开 | ✅ 可私有 | ✅ 可私有 |
| **推荐场景** | 公开资料 | 生产环境 | 内网使用 |

---

## 🎯 最佳实践

### 1. 文件命名规范

```
✅ 好: report-2024.docx, user-guide.pdf
❌ 差: 新建 Microsoft Word 文档.docx, 未命名.pdf
```

**建议**:
- 使用英文或拼音
- 避免空格(用 `-` 或 `_`)
- 包含日期或版本

---

### 2. 定期清理

```bash
# 删除不需要的文件
# 保持仓库整洁
# 避免超过1GB限制
```

---

### 3. 备份重要文件

虽然GitHub很稳定,但建议:
- 本地保留副本
- 或使用多个存储方案

---

### 4. 文档化

在仓库中添加 `README.md`:
```markdown
# 文件存储

## 文件列表
- report.docx - 年度报告
- data.xlsx - 统计数据
- slides.pptx - 演示文稿

## 更新时间
2024-05-19
```

---

## 🚀 进阶: 自动化上传

如果你想自动上传文件,可以使用GitHub API。

### 方法: 使用JavaScript自动上传

```typescript
import axios from 'axios'

/**
 * 通过GitHub API上传文件
 * @param file 文件对象
 * @param token GitHub Personal Access Token
 * @returns 文件URL
 */
const uploadToGitHub = async (
  file: File, 
  token: string,
  username: string,
  repo: string
): Promise<string> => {
  // 读取文件内容
  const content = await file.text()
  const base64Content = btoa(content)
  
  // 调用GitHub API
  const response = await axios.put(
    `https://api.github.com/repos/${username}/${repo}/contents/${file.name}`,
    {
      message: `Upload ${file.name}`,
      content: base64Content,
    },
    {
      headers: {
        'Authorization': `token ${token}`,
        'Accept': 'application/vnd.github.v3+json',
      },
    }
  )
  
  // 返回GitHub Pages URL
  return `https://${username}.github.io/${repo}/${file.name}`
}

// 使用示例
const token = 'your-github-token'  // 在GitHub设置中生成
const url = await uploadToGitHub(file, token, 'username', 'file-storage')
console.log('文件URL:', url)
```

**生成GitHub Token**:
1. 进入: https://github.com/settings/tokens
2. 点击 "Generate new token"
3. 选择权限: `repo` (完全控制私有仓库)
4. 生成并复制Token
5. **妥善保管**,不要泄露!

---

## 📝 总结

✅ **已完成**:
- 注册GitHub账号
- 创建仓库
- 启用GitHub Pages
- 上传文件
- 获取HTTPS URL
- 测试Office在线预览
- 集成到前端代码

✅ **优势**:
- 完全免费
- 自动HTTPS
- 支持Office Online
- 稳定可靠
- 简单易用

✅ **下一步**:
1. 上传你的第一个文件
2. 测试Office预览
3. 集成到项目
4. 分享给同事/同学

---

## 🎉 恭喜你!

现在你已经掌握了使用GitHub Pages存储文件的全部技能!

**你可以**:
- ✅ 免费存储任意文件
- ✅ 获得HTTPS公网URL
- ✅ 在线预览Office文档
- ✅ 全球快速访问

**祝你使用愉快!** 🚀

---

## 📞 需要帮助?

遇到问题可以:
1. 查看GitHub帮助: https://docs.github.com/en/pages
2. 搜索GitHub Issues
3. 在社区提问

**常见资源**:
- GitHub Docs: https://docs.github.com
- GitHub Community: https://github.community
- Stack Overflow: https://stackoverflow.com/questions/tagged/github-pages
