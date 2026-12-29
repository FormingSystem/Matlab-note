function check_representation101(folder)
% 复核 1.1 的两份日志、18 段数值清单和 6 张函数图。可选一个新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    numericDir = '';
    graphDir = '';
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的导出目录。')
        [ok,message,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',message)
        numericDir = fullfile(folder,'forms');
        graphDir = fullfile(folder,'view');
    end
    restore = domain901_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_forms101();
    matchLog(assets,'forms101',logText)
    checkNumbers(blocks)
    check_data_lab(@check_forms101,@forms101_lab,'forms101',numericDir)
    matchLog(assets,'view101',check_view101(graphDir))
    disp('REPRESENTATION101_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumbers(blocks)
    % 直接查未按显示格式舍入的值。三点吻合时，半秒处两条公式和折线给出三个值。
    evalc(blocks(5).code);
    assert(isequal(u(0:2),[1 2 5]) && isequal(w(0:2),[1 2 5]))
    assert(isequal([u(0.5) interp1(0:2,[1 2 5],0.5) w(0.5)],[1.25 1.5 1.625]))
    % 核对定义域排除的点、台阶的右端点和读图题的零点归属。
    evalc(blocks(7).code);
    assert(isequaln(y,[NaN 0 -2 NaN 0 NaN]) && isreal(y))
    evalc(blocks(10).code);
    assert(isequaln(y,[NaN 0 0 1 1 2 NaN]))
    evalc(blocks(15).code);
    assert(isequal(a+b,[0 1 1 1 1 1 0]) && isequaln(y,[NaN 2 0.5 1 1 1 NaN]))
    assert(~a(x==0) && b(x==0))
end
