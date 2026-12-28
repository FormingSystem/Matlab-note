# 第一版复习资料

[返回复习区](../README.md)　·　[新版第一篇](../../Part01/大纲.md)

以下九篇保留初版的案例和习题。按当前目录运行时，从各篇里的程序链接进入。第一版和新版共用的实验图及脚本只保存一份。

- [00　导论](00_导论.md)
- [01　桌面与工作流](01_桌面与工作流.md)
- [02　类型与精度](02_类型与精度.md)
- [03　数学表达式](03_数学表达式.md)
- [04　数组与矩阵](04_数组与矩阵.md)
- [05　程序设计](05_程序设计.md)
- [06　图形](06_图形.md)
- [07　数据文件](07_数据文件.md)
- [08　综合练习](08_综合练习.md)

## 按任务查实验

- **保存和读取 MAT 文件**　[保存一组变量](variables/mat_files/01_保存一组变量.md) · [重开与选择读取](variables/mat_files/02_重开与选择读取.md) · [更新文件与核对记录](variables/mat_files/03_更新文件与核对记录.md) · [存取练习与复算](variables/mat_files/04_存取练习与复算.md)
- **显示限幅与分贝换算**　[仪器读数](expressions/clipping/01_仪器读数.md) · [原始位移与显示位移](expressions/clipping/02_原始位移与显示位移.md) · [显示限幅练习](expressions/clipping/03_显示限幅练习.md) · [电压与分贝](expressions/decibels/01_电压与分贝.md) · [换负载后功率怎样变](expressions/decibels/02_换负载后功率怎样变.md) · [从分贝还原读数](expressions/decibels/03_从分贝还原读数.md) · [分贝计算练习](expressions/decibels/04_分贝计算练习.md)
- **数组与读数**　[偏差与容差](arrays/偏差与容差.md) · [跨批接收](arrays/跨批接收.md)
- **绘图与导出**　[图窗与坐标轴](graphics/01_图窗与坐标轴.md) · [多列与多条曲线](graphics/02_多列与多条曲线.md) · [修改一条曲线](graphics/03_修改一条曲线.md) · [观测与估计](graphics/04_观测与估计.md) · [曲面与等高线](graphics/05_曲面与等高线.md) · [导出与排版](graphics/06_导出与排版.md) · [小结与练习](graphics/07_小结与练习.md)
- **读写文件与检查记录**　[文件和原始记录](data/01_文件和原始记录.md) · [CSV 与表格取值](data/02_CSV与表格取值.md) · [核对采样计划](data/03_核对采样计划.md) · [找到缺帧、空字段与异常码](data/04_找到缺帧、空字段与异常码.md) · [生成报告](data/05_生成报告.md) · [写表与 Excel 回读](data/06_写表与Excel回读.md) · [小结与练习](data/07_小结与练习.md)

## 复算程序和实测结果

下表用于查找初版编号对应的复算脚本和运行记录。每份脚本汇集多组独立输入，日志按实验分段。按主题查一项时，要将该段输入与同段结果配对。

| 实验 | 脚本 | 回显 | 分项记录 |
| --- | --- | --- | --- |
| 电子尺与类型转换 | [p02_lab.m](variables/examples/p02_lab.m) | [运行结果](variables/examples/p02_lab.txt) | [实测摘录](variables/assets/run_log.txt) |
| 电压与公式 | [p03_lab.m](expressions/examples/p03_lab.m) | [运行结果](expressions/examples/p03_lab.txt) | [实测摘录](expressions/assets/run_log.txt) |
| 峰值与下标 | [p04_lab.m](arrays/examples/p04_lab.m) | [运行结果](arrays/examples/p04_lab.txt) | [实测摘录](arrays/assets/run_log.txt) |
| 首次报警与计数 | [p05_lab.m](programming/examples/p05_lab.m) | [运行结果](programming/examples/p05_lab.txt) | [实测摘录](programming/assets/run_log.txt) |
| 采样点与曲线 | [p06_lab.m](graphics/examples/p06_lab.m) | [运行结果](graphics/examples/p06_lab.txt) | [实测摘录](graphics/assets/run_log.txt) |
| 缺帧与文件读写 | [p07_lab.m](data/examples/p07_lab.m) | [运行结果](data/examples/p07_lab.txt) | [实测摘录](data/assets/run_log.txt) |
