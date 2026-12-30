function check_trig303_lab(folder)
% 默认复验随书数值日志和图窗回调。传入一个新目录可导出全部教学图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_trig303();
    saved = fileread(fullfile(here,'..','assets','trig303.txt'),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),logText))
    plots = {'graph303'};
    for i = 1:numel(plots)
        name = plots{i};
        actual = feval(['check_' name]);
        saved = fileread(fullfile(here,'..','assets',[name '.txt']),'Encoding','UTF-8');
        assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual))
    end
    check_data_lab(@check_trig303,@trig303_lab,'trig303',folder)
end
