function check_exponential104(folder)
% 复核 1.4 的两份日志、30 段数值清单和 8 张函数图。可选一个新的导出目录。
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
    [blocks,~,logText] = check_exponent104();
    matchLog(assets,'exponent104',logText)
    checkNumbers(blocks)
    check_data_lab(@check_exponent104,@exponent104_lab,'exponent104',numericDir)
    matchLog(assets,'graph104',check_graph104(graphDir))
    disp('EXPONENTIAL104_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumbers(blocks)
    % 显示精度、数组形状与数学结论分开检验。
    evalc(blocks(1).code);
    assert(isequal(p==q,[true true false false]))
    evalc(blocks(2).code);
    assert(isequal(a,[2 4 8;3 9 27]) && isequal(pairs,[2;9]))
    B = [1 3;0 1];
    assert(isequal(B^2,[1 6;0 1]) && isequal(B.^2,[1 9;0 1]))
    failed = false;
    try
        unused = 2^[1 2 3]; %#ok<NASGU>
    catch
        failed = true;
    end
    assert(failed)
    evalc(blocks(3).code);
    assert(isequal(x(p==q),[-1 1]) && abs(z-(1+1i*sqrt(3)))<1e-14)
    evalc(blocks(5).code);
    assert(all(lo.^2<2 & hi.^2>2 & 2.^lo<2^sqrt(2) & 2.^hi>2^sqrt(2)))
    assert(all(0.5.^lo>0.5^sqrt(2) & 0.5.^hi<0.5^sqrt(2)))
    evalc(blocks(7).code);
    assert(isfinite(u(1)) && isinf(u(2)) && u(3)>0 && u(4)==0)
    evalc(blocks(9).code);
    assert(d(2)<0 && d(3)>0 && isequal(x(d==0),[2 4]))
    % 预先声明与工具箱函数同名的量，再让动态执行的清单写入。
    step = [];
    batch = [];
    evalc(blocks(10).code);
    assert(all(step(n>=4)>=1.28) && all(abs(r.*step-2.^(n+1)./(n+1).^2)<1e-8))
    evalc(blocks(11).code);
    assert(isequal(t(batch==cont),[0 0.5 1]))
    assert(floor(0.3/0.1)==2 && floor(300/100)==3)
    evalc(blocks(12).code);
    assert(A==3 && b==2 && isequal(y,A*b.^t))
    evalc(blocks(13).code);
    assert(isequal(size(W),[151 4]) && isequal(W(101,:),[1 2 4 8]))
    assert(abs(A(101)-419/85)<1e-13 && k==99 && b(k)==1.98)
    % 每个底数用单列左除独立复查，另外核对没有参加拟合的第 4 秒。
    compareGrid(t,y,b,A,S)
    assert(abs(testY-77.832)<1e-4 && testY-76>1 && testY-76<2)
    evalc(blocks(14).code);
    compareGrid(t,y,b,A,S)
    assert(~ismember(3,t) && s==0 && b(k)==0.5 && A(k)==8)
    assert(isequal(v,4*0.5.^(q-1)) && v(4)==1)
    evalc(blocks(15).code);
    assert(isequal(v,w) && isequal(ms(v==err),0) && isequal(volts,[10 6 4]))
    evalc(blocks(16).code);
    assert(all(p<1 & q>1 & r>1) && all(diff(r)<0))
    evalc(blocks(17).code);
    assert(a(end)==0 && b(end)==1)
    assert(isequal(exp(zeros(2)),ones(2)) && isequal(expm(zeros(2)),eye(2)))
    evalc(blocks(18).code);
    assert(tau==2 && abs(v(t==2)-(0.5+3/exp(1)))<1e-14 && isequal(t(v==w),0))
    evalc(blocks(19).code);
    assert(lo<log(1000) && hi>log(1000) && hi-lo==2^-20)
    evalc(blocks(20).code);
    assert(k==71 && x(k)==7 && y(k-1)<1000 && all(y(1:k-1)<=1000))
    assert(isequal(find(exp(7:9)>1000,1),1) && isempty(find(exp(0:6)>1000,1)))
    evalc(blocks(21).code);
    assert(a==4 && b==5 && isempty(c) && v(1)<0.5 && v(2)==0.5)
    evalc(blocks(24).code);
    assert(isequal(x(ok),[0 2]) && all(isnan(y(~ok))) && y(2)==0)
    evalc(blocks(25).code);
    assert(isequal(A*b.^t,y) && A*b^3==6)
    evalc(blocks(26).code);
    assert(isinf(a(3)) && isequal(b,ones(1,3)))
    evalc(blocks(27).code);
    assert(n(k)==5 && a(k-1)==b(k-1))
    evalc(blocks(28).code);
    assert(k==6 && t(k)==1.25 && v(k-1)==1.5 && abs(v(k)-0.5-1/sqrt(2))<1e-14)
    assert(m==7 && t(m)==1.5 && w(m-1)==1.5 && w(m)==1)
    evalc(blocks(29).code);
    compareGrid(t,y,b,A,S)
    assert(k==2 && abs(p-24-16/21)<1e-13)
    evalc(blocks(30).code);
    assert(isequal(f(2,x),-f(0.5,x)) && all(f(1,x)==0))
end

function compareGrid(t,y,b,A,S)
    for i = 1:numel(b)
        col = b(i).^t.';
        coeff = col\y.';
        assert(abs(coeff-A(i))<1e-11)
        assert(abs(norm(col*coeff-y.')^2-S(i))<1e-10)
    end
end
