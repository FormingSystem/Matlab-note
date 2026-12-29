function check_change902(route,folder)
% 基础路线与符号路线分别复算。提供新目录时另存全套图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        route (1,:) char {mustBeMember(route,{'numeric','symbolic'})}
        folder (1,:) char = ''
    end
    restore = domain901_path(); %#ok<NASGU>
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的输出目录。')
        mkdir(folder)
    end
    if strcmp(route,'numeric')
        [parts,~,logText] = check_rates902();
        compareLog('rates902',logText)
        check_data_lab(@check_rates902,@rates902_lab,'rates902',output(folder,'rates'))
        compareLog('plots902',check_plots902(output(folder,'plots')))
        checkRates(parts)
    else
        assert(isempty(assumptions),'请使用没有旧假设的独立练习会话。')
        initialDigits = digits;
        [parts,~,logText] = check_limits902();
        compareLog('limits902',logText)
        check_data_lab(@check_limits902,@limits902_lab,'limits902',output(folder,'limits'))
        checkLimits(parts)
        assert(isempty(assumptions) && digits==initialDigits)
    end
    fprintf('CHANGE902_OK %s\n',route)
end

function path = output(base,name)
    path = '';
    if ~isempty(base)
        path = fullfile(base,name);
    end
end

function compareLog(name,actual)
    here = fileparts(mfilename('fullpath'));
    file = fullfile(fileparts(here),'assets',[name '.txt']);
    saved = fileread(file,'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),actual),'%s 日志有变化。',name)
end

function checkRates(parts)
    % 清单通过 evalc 写入变量。预先声明与已装工具箱函数同名的标识符。
    same = []; %#ok<NASGU>
    rate = []; %#ok<NASGU>
    stepAt0 = []; %#ok<NASGU>
    evalc(parts(1).code);
    assert(abs(avg-(exp(-2)-1))<1e-14 && avg~=(0.812-6)/6)
    evalc(parts(2).code);
    assert(all(diff(r)<0) && V(1)<6+avg)
    evalc(parts(3).code);
    assert(isequal(dv,[-1 -2 -3]) && isequal(dt,[1 2 3]))
    assert(isequal(dv./dt,[-1 -1 -1]) && isequal(diff(v,2),[-1 -1]))
    evalc(parts(4).code);
    assert(isequal(diff(A),[-1 -4;-2 3]) && isequal(diff(A,[],2),[2;-1;4]))
    assert(isequal(size(diff(A,2)),[1 2]) && isequal(size(diff(A,3,1)),[0 2]))
    assert(isequal(size(diff(3)),[0 0]))
    evalc(parts(5).code);
    assert(isequal(r,[-1 -4;-1 1.5]))
    assert(isequal(size(diff(one,1,1)),[0 2]) && isequal(size(diff(one,2)),[1 0]))
    assert(isequal(size(dt),[0 1]) && isequal(size(out),[0 2]))
    assert(isequal(size(diff(stamp)),[0 0]))
    caught = '';
    try
        wrongSize = dv./diff(stamp); %#ok<NASGU>
    catch exception
        caught = exception.identifier;
    end
    assert(strcmp(caught,'MATLAB:sizeDimensionsMustMatch'))
    evalc(parts(6).code);
    assert(isequal(wrong,[-1 -2;-0.5 -1]) && isequal(diag(wrong),right))
    evalc(parts(7).code);
    assert(isequal(good,logical([1 0 1 0 1 1])))
    assert(isequaln(r,[-1 NaN NaN NaN -0.5 -1]))
    evalc(parts(8).code);
    assert(isequal(diff(mV),uint16([0 8])) && isequal(t,[0 5 13]) && isequal(r,[-4 1]))
    assert(mod(261,256)==dt(1) && 261>20)
    assert(isequal(double(diff(w)),3) && isequal(diff(double(w)),4))
    assert(isequal(double(diff(w+uint64(2))),3))
    evalc(parts(9).code);
    assert(isnan(f(1)) && abs(f(0.75)-1.75)<1e-14 && f(1.5)==2.5)
    evalc(parts(10).code);
    assert(isequal(stepAt0([-1 0 1]),[0 1 1]))
    evalc(parts(11).code);
    assert(all(abs(f(a))<1e-12) && all(abs(f(b)-1)<1e-12))
    evalc(parts(12).code);
    assert(all(q<0) && all(dv(h<0)>0) && all(dv(h>0)<0))
    assert(q(5)<-2/exp(1) && q(6)>-2/exp(1))
    evalc(parts(13).code);
    assert(isequal(same,logical([0 0 1])) && q(3)==0)
    assert(abs(q(2)-p(2))>1e-6 && abs(p(3)+2/exp(1))<1e-14)
    evalc(parts(14).code);
    assert(isequal(q,[-1 -1 1 1]))
    evalc(parts(15).code);
    assert(isequal(mid,[2 3.5]) && isequal(rate,[-2 1]))
    evalc(parts(16).code);
    assert(a==b && isequal(diff(v)./diff(t),[-2 -4;1.5 3]))
    evalc(parts(17).code);
    assert(isequal(id,[41;42;43;44]) && isequaln(r,[NaN 2;NaN -2;-3 0]))
    assert(all(A(3:4,2)==0))
    evalc(parts(18).code);
    assert(isequal(y~=z,x==2) && y(2)==5 && z(2)==0)
    evalc(parts(19).code);
    assert(all(f(h)==1) && all(f(-h)==0) && f(0)==0)
    evalc(parts(20).code);
    assert(isequal(V([0 2 4]),[3 5 1]) && all(abs(q-[1 1 -2 -2])<1e-12))
end

function checkLimits(parts)
    evalc(parts(1).code);
    assert(isAlways(subs(den,z,1)==0) && isAlways(L==2) && isAlways(subs(G,z,1)==2))
    evalc(parts(2).code);
    assert(isequaln(double([a b c]),[-1 1 NaN]))
    evalc(parts(3).code);
    assert(isequal(double([limit(F,z,0,'left') limit(F,z,0,'right') ...
        limit(1/z^2,z,0) limit(G,z,Inf) limit(G,z,-Inf)]),[-Inf Inf Inf 1 -1]))
    evalc(parts(4).code);
    assert(isequal(symvar(F,1),x) && isAlways(limit(F)==y))
    assert(isAlways(limit(F,3)==y+6) && isAlways(limit(F,y,3)==2*x+3))
    evalc(parts(5).code);
    assert(isequaln(double([a b c limit(F,z,Inf)]),[-1 1 NaN 1]))
end
