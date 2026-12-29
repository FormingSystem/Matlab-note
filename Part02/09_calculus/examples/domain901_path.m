function restore = domain901_path()
% 仅在图窗或校对期间借用第一篇第 9 章的清单工具。独立脚本不改路径。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    root = fileparts(fileparts(fileparts(here)));
    original = path;
    restore = onCleanup(@() path(original));
    addpath(fullfile(root,'Part01','09_data','examples'))
end
