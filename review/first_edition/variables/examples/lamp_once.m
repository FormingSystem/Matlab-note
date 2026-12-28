% 温度指示灯。运行前在命令窗口给 temp 赋值，单位为摄氏度。
% SPDX-License-Identifier: Apache-2.0
limit = 80;
hot = temp >= limit;
lamp = false;
if hot
    lamp = true;
end
hot
lamp
