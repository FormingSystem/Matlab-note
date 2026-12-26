# MATLAB 专题笔记协作约定

## 开始前

在当前打开的仓库核对完整路径、`git rev-parse --show-toplevel`、`git status --short --branch`、`git diff --cached --name-status` 和 `git remote -v`。默认上游是 [FormingSystem/Matlab-note](https://github.com/FormingSystem/Matlab-note)，主线为 `main`。路径或身份冲突时先说明，不在同名旧副本操作。

先读[首页](README.md)和所改专题的 `README.md`。本仓库独立运行，学习示例只依赖各专题列明的产品。

## 按专题组织

- 像按接口学算法一样，根目录直接放 `P序号_名称/`。名字用简短的英文小写词，已有编号保持不变。每个专题的 `README.md` 直接讲用法，配套的实验、脚本和图片就近存放。按学习问题找材料，不按原理、实验、工程等类别另建平行目录。
- 一道独立练习用一个 `Q序号_题名/`，放在主知识点所属专题里。照 [Q03](P03_vectors/Q03_按步长取数/题目.md) 的方式把题面、手算和程序分为 `题目.md`、`题解.md`、`Q03.m`。题号在全仓唯一，跨专题题目用链接回指先修。题解写明工作目录、运行命令和可核对的结果。短小的随堂练习可以留在正文。
- [首页专题表](README.md#按问题找专题)兼作唯一的人工进度表。新条目从 🔴 未校正开始，作者开始阅读后标 🟡，作者确认后标 🟢。迁移保留人工记录，自动检查和 AI 评审不改变状态。
- 用普通 UTF-8 Markdown 和相对链接。移动、拆分时保留已有文档标识注释，核对首页、专题上下篇、题目、题解、代码、图片与标题链接。维护脚本和测试集中在 `tools/`，提交钩子与模板在 `.githooks/`。
- 中文讲解从具体输入开始，先预测再执行，解释哪里产生差异，换一个条件复验。代码用中文注释，写明尺寸、单位、精度、版本和依赖。独立示例从干净工作区开始，主函数与文件同名。编写或评审教学内容时按 `$review-teaching-docs` 逐专题独立命题、仅据正文作答、复验反例。对外提供材料要有授权，区分实际外审和本地验证。

## 复验

Windows 环境检查用[首页命令](README.md#windows-批量检查)。`matlab.exe -wait` 等待进程退出，`-sd` 指向仓库的 `P00_start/`。遇到找不到函数，先核对起始目录和 `which check_environment -all`，无需修改全局搜索路径。输出 `MATLAB_NOTE_OK result=[5; 11]` 且退出码为 0 才通过。通用主机检查只验证基础矩阵运算，其他依赖按专题实测。排错见[运行环境](P00_start/README.md#怎样判断检查是否通过)。

修改示例后在对应目录运行受影响的 `.m` 文件，并单独复算正文代码和故意报错的反例。验算专题在 `P05_verification/` 运行 [check_formulas](P05_verification/实验.md#运行带断言的检查函数)，应看到 `FORMULAS_OK`。单题在各自目录运行同编号函数，应看到对应的 `Qxx_OK`。这些函数只检验固定输入。

文档检查使用 Python 3.12。在根目录的 PowerShell 首次准备专用环境时执行前两行。日常运行第三行，修改检查器时再运行第四行。Bash 使用 `.cache/doc_tools/bin/python`。

```powershell
python -m venv .cache/doc_tools
& .\.cache\doc_tools\Scripts\python.exe -m pip install -r tools/requirements.txt
& .\.cache\doc_tools\Scripts\python.exe -B tools/check_repository.py
& .\.cache\doc_tools\Scripts\python.exe -B -m unittest discover -s tools -p 'test_*.py'
```

[检查器](tools/check_repository.py)应报告问题 0，[回归](tools/test_repository.py)应显示 `OK`。检查范围为工作树中的本地链接、常用标题锚点、已有标识、专题进度和配套文件。提交前还要对照暂存内容确认从首页能到达正文、实验、题面、题解和代码。

本地复用资料放在根目录 `.cache/`，临时验收另建独立目录。隔离 `TEMP`、`TMP` 和 `MATLAB_PREFDIR`，用 `prefdir` 核对。只关闭本次进程并清理本次临时文件，保留真实工程、用户工作和约定的验收成果。

## 提交和维护

当前克隆首次启用提交检查前，先核对已有配置，确认无冲突后使用以下命令。

```bash
git config --local core.hooksPath .githooks
git config --local commit.template .githooks/commit-template.txt
git config --local pull.ff only
git ls-files --stage -- ':(top).githooks/commit-msg'
```

在子目录核对钩子时相对路径可能返回空结果。上面的 `:(top)` 从仓库根查找，须看到模式 `100755` 和[钩子路径](.githooks/commit-msg)。按[模板](.githooks/commit-template.txt)写中文结果、空行和条目明细。每个独立主题带上必要的测试与文档，验证后及时提交。精确暂存，检查 `git diff --check`、`git diff --cached --check`、实际差异和未跟踪项。只有明确要求时才推送，核对远端提交。交付时列出提交号、实测范围和限制。

交付前主动更新本文件中变化的长期约定、环境、工具、目录和已失效命令，同步首页和相关入口。可复现故障要写明适用环境、症状、检查方法、原因、处理、复验命令和成功标志，重跑失败动作后再记录。未解除的阻断列明复现条件。同一问题原处更新，规则不变时不写流水账。只读或限定路径的任务遵守用户范围。临时授权、个人路径、凭据和许可编号不入库。许可范围见[首页](README.md#笔记和代码怎样复用)，变更须经权利人确认。

<!-- id: repository.agents -->
<!-- id: governance.architecture -->
<!-- id: governance.git -->
