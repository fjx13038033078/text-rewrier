# text-rewriter 本地 Web 版

这是仿照 aigc-rewriter-main 启动方式制作的本地版。

## 使用方法

1. 解压整个文件夹。
2. 双击 `start.bat`。
3. 浏览器会打开：

   http://127.0.0.1:8181

## 它会自动做什么

- 如果没有模型，会尝试下载：

  `qwen3-rewriter-20260511-0338-Q4_K_M.gguf`

  优先使用：

  `https://hf-mirror.com/skskk/text-rewriter/resolve/main/qwen3-rewriter-20260511-0338-Q4_K_M.gguf`

- 如果没有 `llama-server.exe`，会尝试下载并解压 llama.cpp Windows CUDA 版。
- 启动时使用 `--path .`，所以 `index.html` 会作为本地页面访问。

## 如果自动下载失败

把以下文件手动放到本目录或子目录：

- `qwen3-rewriter-20260511-0338-Q4_K_M.gguf`
  `https://huggingface.co/skskk/text-rewriter/tree/main`
- `llama-server.exe`

然后重新双击 `start.bat`。

## 目录结构

```text
text-rewriter-aigc-style/
├── start.bat
├── index.html
└── README.md
```
