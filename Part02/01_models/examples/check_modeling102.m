function check_modeling102(folder)
% 复核 1.2 的两份日志、24 段数值清单和 9 张函数图。可选一个新的导出目录。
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
        numericDir = fullfile(folder,'models');
        graphDir = fullfile(folder,'chart');
    end
    restore = domain901_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_models102();
    matchLog(assets,'models102',logText)
    checkNumbers(blocks)
    check_data_lab(@check_models102,@models102_lab,'models102',numericDir)
    matchLog(assets,'chart102',check_chart102(graphDir))
    disp('MODELING102_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumbers(blocks)
    % 在相同的四笔记录上核对拟合参数、残差方向和首次超限的下标。
    evalc(blocks(3).code);
    assert(max(abs(p-[9.9 -9.5]))<1e-12)
    assert(max(abs(r-[1.6 -1.3 -2.2 1.9]))<1e-12)
    edge = NaN; % 预先声明，避免将清单变量解析为同名函数。
    evalc(blocks(4).code);
    assert(abs(edge-29.5/9.9)<1e-12 && gridI(k)==3)
    assert(polyval(p,gridI(k-1))<=20 && polyval(p,gridI(k))>20)
    evalc(blocks(6).code);
    assert(isscalar(q) && abs(q-3)<1e-12 && all(abs(p-[-2 0 18])<1e-12))
    evalc(blocks(9).code);
    assert(abs(k-712/354)<1e-12 && abs(sum(r2.^2)-169/177)<1e-12)
    evalc(blocks(10).code);
    assert(~ismember(q,I) && abs(pred(1)-15.25)<1e-12)
    assert(abs(pred(2)-712/354*6.25)<1e-12 && obs==12.6)
    evalc(blocks(11).code);
    assert(isequaln(y,[0 NaN 2 3]))
    evalc(blocks(14).code);
    assert(isequal(a(isnan(y)),[60 300]))
    evalc(blocks(23).code);
    assert(isequal(size(wrong),[3 3]) && isequal(size(r),[3 1]))
    % 拟合误差与留出误差给出相反的次序。
    evalc(blocks(24).code);
    assert(~ismember(q,x) && sum(r(1,:).^2)>sum(r(2,:).^2))
    assert(abs(obs-pred(1))<abs(obs-pred(2)))
end
