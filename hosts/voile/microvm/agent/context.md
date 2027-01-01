## voile-agent 虚拟机

- 禁止遍历 `/nix/store`，包括在其根目录使用通配符、递归搜索或列出全部条目
- `/nix/store/*/bin/...` 等通配符会在管道执行前由 shell 展开，可能耗尽内存，接 `head` 也无法避免
- 优先使用 `command -v`、`readlink -f` 或 `nix eval --raw` 定位目标，只访问已确定的具体路径

## 项目上下文

- 若项目根目录存在 `.agents/README.md`，开始工作前先阅读，并按需查阅其中引用的文档
