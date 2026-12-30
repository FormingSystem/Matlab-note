function check_chain304c_lab(folder)
% 不传参数时复验图文日志与教学图窗。传入新目录，同时导出 22 幅数值图窗和 6 幅图。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    [~,~,logText] = check_chain304c();
    data = fullfile(here,'..','assets');
    matchLog(data,'chain304c.txt',logText)
    check_data_lab(@check_chain304c,@chain304c_lab,'chain304c',folder)
    if ~isempty(folder)
        folder = fullfile(folder,'plots');
    end
    matchLog(data,'graph304c.txt',check_graph304c(folder))
end

function matchLog(data,name,actual)
    saved = fileread(fullfile(data,name),'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual))
end
