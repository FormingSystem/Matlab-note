function cleanup = alarm_helpers()
% 仅在组装图窗、解析清单或复验时载入第 9 章共用显示工具。
% SPDX-License-Identifier: Apache-2.0
    folder = fileparts(mfilename('fullpath'));
    part = fileparts(fileparts(folder));
    original = path;
    cleanup = onCleanup(@() path(original));
    addpath(fullfile(part,'09_data','examples'))
end
