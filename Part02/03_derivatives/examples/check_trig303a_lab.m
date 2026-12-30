function check_trig303a_lab(folder)
% 默认复验随书数值日志和图窗回调。传入一个新目录可导出全部教学图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_trig303a();
    saved = fileread(fullfile(here,'..','assets','trig303a.txt'),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),logText))
    actual = check_graph303a();
    saved = fileread(fullfile(here,'..','assets','graph303a.txt'),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual))
    check_data_lab(@check_trig303a,@trig303a_lab,'trig303a',folder)
end
