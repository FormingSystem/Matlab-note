function check_inputs801(route,folder)
% check_inputs801('numeric') 无需符号工具箱。可另指定尚不存在的图窗导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        route (1,:) char {mustBeMember(route,{'numeric','symbolic'})}
        folder (1,:) char = ''
    end
    restore = inputs801_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    if strcmp(route,'numeric')
        readCases = @check_values801;
        openLab = @values801_lab;
        name = 'values801';
    else
        readCases = @check_symbols801;
        openLab = @symbols801_lab;
        name = 'symbols801';
    end
    [~,~,actual] = readCases();
    logPath = fullfile(fileparts(here),'assets',[name '.txt']);
    published = fileread(logPath,'Encoding','UTF-8');
    assert(strcmp(strrep(published,sprintf('\r\n'),newline),actual), ...
        '%s 的实测日志与随书文本不符。',name)
    check_data_lab(readCases,openLab,name,folder)
end
