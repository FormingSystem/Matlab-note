% 电子尺从零位向右，每格 1.5 mm
rawCode = 2;
zeroCode = 1;
steps = rawCode - zeroCode;
offset_mm = 1.5*steps

% 基础 MATLAB。码为模拟读数，每增加 1 代表向右移动一格。
% SPDX-License-Identifier: Apache-2.0
