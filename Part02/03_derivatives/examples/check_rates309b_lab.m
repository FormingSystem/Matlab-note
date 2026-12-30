function check_rates309b_lab(folder)
% 默认复验随书数值日志和图窗回调。传入一个新目录可导出全部教学图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_rates309b();
    saved = fileread(fullfile(here,'..','assets','rates309b.txt'),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),logText))
    check_data_lab(@check_rates309b,@rates309b_lab,'rates309b',folder)
end
