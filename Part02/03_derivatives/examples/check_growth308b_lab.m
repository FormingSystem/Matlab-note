function check_growth308b_lab(folder)
% 不传参数时复验图文日志与教学图窗。传入新目录，同时导出 9 幅数值图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_growth308b();
    data = fullfile(here,'..','assets');
    matchLog(data,'growth308b.txt',logText)
    check_data_lab(@check_growth308b,@growth308b_lab,'growth308b',folder)
    matchLog(data,'graph308b.txt',check_graph308b())
end

function matchLog(data,name,actual)
    saved = fileread(fullfile(data,name),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual))
end
