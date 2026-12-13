# 经历配图放这里

把图片放进本目录，然后在 `content.json` 里对应经历的 `"images"` 数组里写文件名：

```json
"images": [
  { "src": "images/project-1.jpg", "caption": "上线当天的数据看板" },
  { "src": "images/project-2.jpg", "caption": "和团队的合影" }
]
```

说明：

- **建议尺寸**：宽 1200px 以内，单张 200KB 以内（太大首屏会慢）
- 格式：jpg / png / webp 都行
- `caption` 可省略
- 卡片里按 **2 列网格**显示、按 4:3 裁切，点图会在新标签页打开原图
- 路径写错不会破图：那一格会自动隐藏
- 改完刷新页面即可，不需要重新构建
