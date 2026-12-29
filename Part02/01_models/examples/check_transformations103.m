function check_transformations103(folder)
% 复核 1.3 的两份日志、28 段数值清单和 8 张函数图。可选一个新的导出目录。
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
        numericDir = fullfile(folder,'numbers');
        graphDir = fullfile(folder,'graphs');
    end
    restore = domain901_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_transform103();
    matchLog(assets,'transform103',logText)
    checkNumbers(blocks)
    check_data_lab(@check_transform103,@transform103_lab,'transform103',numericDir)
    matchLog(assets,'graph103',check_graph103(graphDir))
    disp('TRANSFORMATIONS103_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumbers(blocks)
    % 另验未舍入数值、时钟原点和原始位置，不能只检查显示字符串。
    evalc(blocks(2).code);
    assert(isequal(size(a),[4 5]) && isequal(t,[0 0.25 0.5 0.75 1]))
    assert(isequal(find(a(2,:)==2.5),2) && isequal(find(a(3,:)==2.5),3))
    assert(isequal(find(a(4,:)==2.5),[1 5]))
    evalc(blocks(3).code);
    assert(isequal(whole,[4 5 3]) && isequal(swing,[2 3 1]))
    evalc(blocks(6).code);
    assert(isequal(x,[1 0.5 -1]) && isequal(y,[3 1 -1]) && isequal(y,z))
    assert(~isreal(sqrt(2*(1-1.1))))
    evalc(blocks(8).code);
    assert(isequal(t,1:5) && abs(pred-2-0.6*sqrt(2))<1e-12)
    assert(abs(pred-2.87)<=0.03 && max(abs(v(t)-v(t+4)))<1e-12)
    evalc(blocks(10).code);
    assert(a==1 && b==0 && c==0)
    evalc(blocks(11).code);
    assert(isequal(x(use),[0 1]) && isequal(isnan(q),[true false false true true]))
    assert(q(2)==0 && abs(q(3)-1/sqrt(3))<1e-12)
    evalc(blocks(13).code);
    assert(isa(h,'function_handle') && isnumeric(v) && apply(h,1)==apply(v,1))
    assert(apply(h,2)==9 && apply(v,2)==16 && apply(h,3)==16)
    failed = false;
    try
        apply(v,3);
    catch err
        failed = strcmp(err.identifier,'MATLAB:badsubscript');
    end
    assert(failed)
    evalc(blocks(15).code);
    assert(isequal(x(~inner),-1) && isequal(x(inner & ~ok),10))
    assert(isequal(isnan(y),~ok) && max(abs(y(ok)-[sqrt(3) sqrt(2) 1 0]))<1e-12)
    evalc(blocks(16).code);
    assert(~isreal(g(-4)) && raw(1)==-4 && isnan(y(1)))
    evalc(blocks(17).code);
    assert(isequal(u,[0 1]) && max(abs(y-[1 cos(1)^2]))<1e-12)
    i = []; % 本段的 i 是电流数组，需避免被检查函数预先解析为虚数单位。
    evalc(blocks(18).code);
    assert(isequal(i,[0 1 2 3]) && isequaln(y,[0 2 8 NaN]) && model(1250)==18)
    evalc(blocks(19).code);
    assert(isequal(k,[3 4 0 1]) && isequaln(y,[9 1 NaN 4]))
    evalc(blocks(21).code);
    assert(max(abs(y(t)-[3+sqrt(2)/2 3 2 3 4]))<1e-12)
    evalc(blocks(23).code);
    assert(isequal(x(isnan(q)),[-1 2]) && isequal(x(isnan(y)),3))
    evalc(blocks(24).code);
    assert(isequal(x(a & ~b),[-1 1]) && isequal(x(~a),0))
    assert(isequal(isnan(y),~b) && max(abs(y(b)-1/sqrt(3)))<1e-12)
    evalc(blocks(25).code);
    assert(f(g(2))==2 && g(f(2))==2 && f(g(-2))==0 && g(f(-2))==3)
    evalc(blocks(26).code);
    assert(H(0)==1 && isequal(u-v,[0 0 2 6 6]))
    t = [1.99 2 2.01 4.99 5 5.01];
    assert(max(abs(2*r(t-2)-2*r(t-5)-min(6,2*max(0,t-2))))<1e-12)
    evalc(blocks(28).code);
    assert(isequal(e,flip(e)) && isequal(o,-flip(o)) && isequal(e+o,f(x)))
end
