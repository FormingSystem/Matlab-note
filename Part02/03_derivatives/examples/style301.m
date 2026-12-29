function style301(varargin)
% 与前两章共用绘图样式。单独运行一个绘图节也能找到样式，调用结束恢复原路径。
% SPDX-License-Identifier: Apache-2.0
    restore = derivatives301_path(); %#ok<NASGU>
    style206(varargin{:})
end
