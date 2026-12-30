function restore = applications4_path()
% 仅在检查和图窗回调期间使用共用图窗程序和第 1、2 章的绘图样式。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    original = path;
    restore = onCleanup(@() path(original));
    addpath(fullfile(fileparts(here),'..','01_models','examples'))
    addpath(fullfile(fileparts(here),'..','02_limits','examples'))
    root = fileparts(fileparts(fileparts(here)));
    addpath(fullfile(root,'Part01','09_data','examples'))
end
