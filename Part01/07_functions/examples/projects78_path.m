function restore = projects78_path()
% 仅在检查和图窗回调期间使用共用图窗程序。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    original = path;
    restore = onCleanup(@() path(original));
    addpath(fullfile(fileparts(fileparts(here)),'09_data','examples'))
end
