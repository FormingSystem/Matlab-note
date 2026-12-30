function check_rate307a_lab(folder)
% 不传参数时复验图文日志与教学图窗。传入新目录，同时导出 22 幅数值图窗和 8 幅图。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_rate307a();
    data = fullfile(here,'..','assets');
    matchLog(data,'rate307a.txt',logText)
    check_data_lab(@check_rate307a,@rate307a_lab,'rate307a',folder)
    if ~isempty(folder)
        folder = fullfile(folder,'plots');
    end
    matchLog(data,'graph307a.txt',check_graph307a(folder))
end

function matchLog(data,name,actual)
    saved = fileread(fullfile(data,name),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual))
end
