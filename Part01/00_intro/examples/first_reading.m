% 外壳与室温均为模拟读数，单位为摄氏度。
% 在命令行逐行输入时，跳过这些以百分号开头的说明。
% SPDX-License-Identifier: Apache-2.0

% 一、不指定名字，观察 ans。
80 - 20

% 二、给初始读数和温差命名。
temp = 80
room = 20
delta = temp - room

% 三、十分钟后只改外壳温度，查看原来的温差。
temp = 50
delta

% 四、重新计算并写回温差。
delta = temp - room

% 五、反向相减，不给结果指定名字。
room - temp
