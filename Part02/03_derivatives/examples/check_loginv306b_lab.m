function check_loginv306b_lab(folder)
% 不传参数时复验图文日志与教学图窗。传入新目录，同时导出 30 幅数值图窗和 3 幅图。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_loginv306b();
    data = fullfile(here,'..','assets');
    matchLog(data,'loginv306b.txt',logText)
    check_data_lab(@check_loginv306b,@loginv306b_lab,'loginv306b',folder)
    if ~isempty(folder)
        folder = fullfile(folder,'plots');
    end
    matchLog(data,'graph306b.txt',check_graph306b(folder))
end

function matchLog(data,name,actual)
    saved = fileread(fullfile(data,name),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual))
end
