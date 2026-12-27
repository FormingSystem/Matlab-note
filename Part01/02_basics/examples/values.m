% 第 2 章　变量、表达式与数据类型。用基础 MATLAB，在独立的空白工作区运行。
% 每个节可独立运行。整份运行时，命令行保留各次输出，工作区只保留各变量最后一次的值。
% SPDX-License-Identifier: Apache-2.0

%% 【01】2.1 赋值与更新
a = 2;
b = a;
a = a + 3
c = a + b
b
b = a;
c = a + b

%% 【02】2.1 变量名与续行
step = 2;
Step = 8;
pitch = 2.5e-1;
x = step * ...
    pitch    % 位移，单位 mm
y = Step * pitch

%% 【03】2.2 一元符号与标量除法
a = +5
b = -5
p = 5/2
q = 2\5
r = 5\2

%% 【04】2.2 分组与乘方
p = 12/2*3
q = 12/(2*3)
u = -2^2
v = (-2)^2
w = 2^3^2
z = 2^(3^2)

%% 【05】2.3 行向量与列向量
r = [3 6 7]
c = [3;6;7]
t = 6:-2:1
blank = 1:0

%% 【06】2.3 位置与下标
A = [1 3;2 6;3 7]
v = A(:,2)
x = v(2)
last = A(end,:)
part = v(1:2:end)

%% 【07】2.4 输入与输出
A = [1 3;2 6;3 7];
d = size(A)
[m,n] = size(A)
cols = size(A,2)

%% 【08】2.4 峰值与位置
v = [-2 1 -5 4 5];
[peak,k] = max(abs(v))
original = v(k)
[~,pos] = max(v)

%% 【09】2.5 转换时机
u = uint8(2);
late = double((u-1)*1.5)
early = (double(u)-1)*1.5
mix = [uint8(2) 1.5]
kind = class(mix)

%% 【10】2.5 浮点间距
t = single(2^24);
step = eps(t)
lost = (t+1)-t
kept = (double(t)+1)-double(t)

%% 【11】2.6 字符向量和字符串标量
tag = "03"
ch = char(tag)
s = string(ch)
a = size(ch)
b = size(s)

%% 【12】2.6 标签和读数
tag = "03";
raw = ["3" "ERR"];
n = str2double(raw)
id = str2double(tag)
label = "CH" + tag
codes = double('03')

%% 【13】综合练习 带符号的峰值
tags = ["03" "08" "11"];
raw = ["-6" "4" "6"];
x = str2double(raw);
[p,k] = max(abs(x))
channel = tags(k)
u = x(k)*0.25

%% 【14】综合练习 调换两个通道
tags = ["11" "08" "03"];
raw = ["6" "4" "-6"];
x = str2double(raw);
[p,k] = max(abs(x))
channel = tags(k)
u = x(k)*0.25
