# 第一次打开 MATLAB

[专题目录](../README.md) · [运行检查](#检查当前运行的是哪个-matlab) · [分数线和赋值](../P01_scalar/README.md)

打开 MATLAB，找到**命令窗口**（Command Window），在 `>>` 后输入 `1 + 2`，按回车。看到 `ans` 和 `3` 就能开始。`>>` 是提示符，不用输入。没有给结果起名时，MATLAB 会用 `ans` 暂存这次的值，下一次未命名的计算可能把它换掉。启动遇到问题，可查[运行检查](#怎样判断检查是否通过)。

每个 MATLAB 代码块都从自己的输入开始。用空白工作区，按行从上到下运行，输入半角符号。先遮住代码后的解释，写下预期数值和排列，再回车。短练习的核对放在各专题末尾。

## 先算一个数

先试一小步。把 3 乘以 3，减去 3，再把所得的数除以 2。结果是 3。把最初输入的数叫作 `x`，把这一步的结果叫作 `u`，就得到了下面左边的式子。现在只需要看懂这一半。

$$
u=\frac{3x-3}{2},\qquad y=\sqrt{u^2+16}
$$

学完后，你能把左右两步都写成 MATLAB 命令，一次给出一排 `x`，还能检查每个 `y` 是否对应正确的输入。只需会四则运算，平方和开方可以在[函数专题](../P02_functions/README.md)里学。例子使用不带物理单位的实数，角度会单独标明单位。在基础 MATLAB R2026b 上验证，无需额外工具箱。

能得到 `ans = 3` 就可以开始学[分数线和赋值](../P01_scalar/README.md)。下方的环境检查供排错和复验时使用，命令行示例需要 Git。

## 检查当前运行的是哪个 MATLAB

Windows 的启动命令见[首页的 PowerShell 命令](../README.md#windows-批量检查)。多版本共存时，先在 PowerShell 运行 `Get-Command matlab.exe -All` 查看候选项，再对照实际输出的发行版和架构。路径包含空格时，用调用运算符 `&` 执行已解析的路径。`-sd` 将起始目录指向仓库的 `P00_start/`，`-batch` 运行函数，`-wait` 让 Windows 的调用方拿到退出状态。选项见 [MathWorks 的 Windows 启动说明](https://www.mathworks.com/help/matlab/ref/matlabwindows.html)。

已打开 MATLAB 时，可把当前文件夹切换到本仓库的 `P00_start/`，执行以下命令。第一条应指向本仓库的 [check_environment.m](check_environment.m)。若有同名函数，先排除路径遮蔽，无须永久修改 MATLAB 搜索路径。

```matlab
which check_environment -all
check_environment
```

Linux 或 macOS 的 Bash 可在仓库内执行以下命令。这个入口需要终端能找到 `matlab`，尚未在这两个平台实测。

```bash
root=$(git rev-parse --show-toplevel) &&
  matlab -sd "$root/P00_start" -batch "check_environment"
```

## 怎样判断检查是否通过

| 观察 | 能确认的范围 | 下一步 |
| --- | --- | --- |
| 无法解析命令 | 当前 Shell 未找到可执行文件 | 查找已安装版本，核对当前会话的搜索路径 |
| 能启动但找不到函数 | MATLAB 没有定位到目标文件 | 检查 Git 根、起始目录和同名文件 |
| 报告产品授权或启动错误 | 本次会话尚不能完成检查 | 按原始错误查对应产品和会话，分享前隐藏个人信息及许可编号 |
| 输出版本后触发断言 | 目标函数已经运行，结果与固定输入不符 | 核对实际执行的函数和输入，保留失败状态 |
| 输出 `MATLAB_NOTE_OK result=[5; 11]` 且退出码为 0 | 本次基础矩阵计算和断言通过 | 继续运行目标笔记的专用示例和断言 |

当前已在 Windows、PowerShell 7 和 MATLAB R2026b（`win64`）上用非交互命令通过检查。它不要求所有读者安装相同版本，也不能证明 Simulink、特定工具箱、MEX 编译或硬件部署可用。

## 维护者怎样复验

在新进程中复跑首页命令。需要隔离时，在忽略的 `.cache/` 下创建本次专用的临时目录和偏好目录，分别为测试进程指定 `TEMP`、`TMP` 和 `MATLAB_PREFDIR`。用 MATLAB 的 `prefdir` 核对实际生效位置。退出后只清理本次目录，不修改常用会话、全局路径或真实安装。

版本相关的失败要记录实际发行版、操作系统、所需产品、最短输入和可观察症状。能稳定复现并解决时，按[项目约定](../AGENTS.md)更新对应规则和复验入口。

[专题目录](../README.md) · 接着学　[分数线和赋值](../P01_scalar/README.md)

<!-- id: engineering.matlab.environment -->
<!-- id: knowledge.formulas.outline -->
