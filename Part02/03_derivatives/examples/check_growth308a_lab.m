function check_growth308a_lab(folder)
% 默认复验随书数值日志和图窗回调。传入一个新目录可导出全部教学图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_growth308a();
    saved = fileread(fullfile(here,'..','assets','growth308a.txt'),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),logText))
    plots = {'graph308a'};
    for i = 1:numel(plots)
        name = plots{i};
        actual = feval(['check_' name]);
        saved = fileread(fullfile(here,'..','assets',[name '.txt']),'Encoding','UTF-8');
        assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual))
    end
    check_data_lab(@check_growth308a,@growth308a_lab,'growth308a',folder)
end
