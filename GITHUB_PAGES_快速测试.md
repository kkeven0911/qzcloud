# 🚀 GitHub Pages 快速测试指南

> **你的GitHub Pages URL**: https://kkeven0911.github.io/file-storage/

---

## ✅ 已完成配置

1. ✅ 配置文件已创建: `src/config/fileStorage.ts`
2. ✅ GitHub用户名已设置: `kkeven0911`
3. ✅ 仓库名已设置: `file-storage`
4. ✅ FileEditor组件已修改,优先使用GitHub Pages

---

## 📝 测试步骤

### 第1步: 上传测试文件到GitHub

1. **访问你的仓库**:
   ```
   https://github.com/kkeven0911/file-storage
   ```

2. **点击 "Add file" → "Upload files"**

3. **上传以下测试文件**(至少上传一个):
   
   **推荐测试文件**:
   - `test.pdf` - PDF文档
   - `report.docx` - Word文档
   - `data.xlsx` - Excel表格
   - `slides.pptx` - PPT演示文稿

4. **点击 "Commit changes"**

5. **等待2-3分钟**(GitHub Pages部署需要时间)

---

### 第2步: 测试文件直接访问

在浏览器中访问(替换成你实际上传的文件名):

```
https://kkeven0911.github.io/file-storage/test.pdf
```

**预期结果**:
- ✅ PDF直接在浏览器中显示
- ✅ HTTPS绿色锁图标
- ✅ 无安全警告

**如果看到404**:
- 等待2-3分钟再试
- 检查文件名是否正确(包括扩展名)
- 检查大小写(URL区分大小写)

---

### 第3步: 测试Office文档预览

如果你上传了Word文档:

```
https://view.officeapps.live.com/op/view.aspx?src=https://kkeven0911.github.io/file-storage/report.docx
```

**预期结果**:
- ✅ Word文档在线显示
- ✅ 可以滚动查看
- ✅ 无需下载

---

### 第4步: 前端集成测试

1. **启动开发服务器**:
   ```bash
   npm run dev
   ```

2. **打开浏览器**:
   ```
   http://localhost:3000
   ```

3. **登录系统**

4. **进入"文件管理"**

5. **双击一个文件**(文件名必须与GitHub上的文件名完全一致)

   **例如**: 如果你在GitHub上上传了 `test.pdf`,就在前端输入 `test.pdf`

6. **观察控制台输出**:
   ```
   ✅ 使用 GitHub Pages URL: https://kkeven0911.github.io/file-storage/test.pdf
   ```

7. **预期结果**:
   - ✅ PDF正常预览
   - ✅ Word/Excel/PPT通过Office Online预览
   - ✅ 右上角无工具栏(PDF)

---

## 🔧 常见问题

### Q1: 文件404错误

**原因**: 
- 文件名错误
- GitHub Pages还在部署
- 路径错误

**解决方法**:
```bash
# 1. 检查GitHub仓库中的文件名
# 访问: https://github.com/kkeven0911/file-storage

# 2. 等待2-3分钟

# 3. 直接在浏览器测试
https://kkeven0911.github.io/file-storage/你的文件名.pdf
```

---

### Q2: Office预览显示空白

**原因**:
- URL编码问题
- 文件不是真正的Office格式
- 文件损坏

**解决方法**:
```typescript
// 确保使用encodeURIComponent
const url = `https://view.officeapps.live.com/op/view.aspx?src=${encodeURIComponent(fileUrl)}`
```

**测试文件是否有效**:
```
直接在浏览器打开: https://kkeven0911.github.io/file-storage/file.docx
如果能下载,说明文件有效
```

---

### Q3: 前端找不到文件

**原因**:
- 文件名不一致
- 需要刷新页面

**解决方法**:
1. 确保前端输入的文件名与GitHub上的完全一致
2. 刷新浏览器页面(Ctrl+F5)
3. 检查控制台日志

---

## 📊 工作流程

```
用户上传文件到GitHub
    ↓
GitHub Pages自动生成HTTPS URL
https://kkeven0911.github.io/file-storage/file.pdf
    ↓
前端输入文件名
    ↓
FileEditor构造完整URL
    ↓
DocumentViewer加载
    ↓
PDF: 直接iframe显示
Office: Microsoft Online Viewer预览
    ↓
✅ 成功!
```

---

## 💡 实用技巧

### 技巧1: 批量上传

如果要上传多个文件:
1. 在电脑上整理好文件夹
2. 一次性拖拽所有文件到GitHub
3. 点击 "Commit changes"

### 技巧2: 组织文件结构

建议创建文件夹:
```
file-storage/
├── documents/
│   ├── report.pdf
│   └── contract.docx
├── spreadsheets/
│   └── data.xlsx
└── presentations/
    └── slides.pptx
```

对应的URL:
```
https://kkeven0911.github.io/file-storage/documents/report.pdf
```

### 技巧3: 更新文件

如果要替换文件:
1. 上传同名文件
2. 覆盖旧文件
3. 等待1-2分钟(缓存刷新)

---

## ✅ 验证清单

完成测试后,逐项检查:

- [ ] GitHub仓库中有文件
- [ ] 可以直接访问文件URL
- [ ] PDF能在浏览器中显示
- [ ] Office文档能在线预览
- [ ] 前端能正确加载文件
- [ ] 控制台显示GitHub Pages URL
- [ ] 预览功能正常

---

## 🎯 下一步

测试成功后,你可以:

1. **上传更多文件**到GitHub
2. **分享给同事/同学**使用
3. **集成到生产环境**
4. **添加自动化上传**功能(可选)

---

## 📞 需要帮助?

如果遇到问题:
1. 检查浏览器控制台(F12)
2. 查看网络请求(Network标签)
3. 确认文件名完全一致
4. 等待GitHub Pages部署完成

**祝你测试顺利!** 🚀
