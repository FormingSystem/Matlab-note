function check_revision101(folder)
% 复核 第 1 章复习的两份日志、20 段数值清单和 5 张函数图。可选一个新的导出目录。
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
    [blocks,~,logText] = check_review101();
    matchLog(assets,'review101',logText)
    checkNumbers(blocks)
    check_data_lab(@check_review101,@review101_lab,'review101',numericDir)
    matchLog(assets,'graph1rev',check_graph1rev(graphDir))
    disp('REVISION101_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumbers(blocks)
    % 比较原值和位置，不能只用屏幕上的舍入值判断。
    evalc(blocks(1).code);
    assert(isequal(find(reach),1:3) && isequal(find(ok),1:4))
    assert(isnan(R(5)) && R(4)==4000 && R(2)==1500)
    assert(abs(R(3)-2000)<1e-10 && all(abs(V(R(ok))-q(ok))<1e-13))
    evalc(blocks(2).code);
    assert(isequal(t(u==4),[1 2]) && u(t==2)==4)
    evalc(blocks(3).code);
    assert(all(f(-x)==-y) && all(diff(y)>=0) && f(0)>f(0.5))
    evalc(blocks(4).code);
    assert(isequal(x(a),-1:2) && isequal(x(b),[-1 0 2]))
    assert(isequal(x(c),0:2) && isequal(a,d) && f(g(2))~=g(f(2)))
    evalc(blocks(5).code);
    assert(isequal(x,[1 0 -2]) && isequal(g(x),[1 -2 -14]))
    evalc(blocks(6).code);
    assert(max(abs(p-[-30 30 30]))<1e-12 && max(abs(sind(p)-u))<1e-13)
    evalc(blocks(7).code);
    assert(isequal(f(s+t)-f(s)-f(t),[0 4]))
    evalc(blocks(8).code);
    assert(all(s.^2==t.^2) && isequal(s.^3==t.^3,s==t))
    evalc(blocks(9).code);
    assert(isequal(2*a,y) && isequal(2*b,[1 0.5]))
    evalc(blocks(10).code);
    assert(isequal(f(g(x)),g(f(x))) && all(h(g(x))-g(h(x))==-2))
    evalc(blocks(11).code);
    assert(all(abs(a-c)<1e-14) && abs(imag(b(2))-2*pi)<1e-13 && imag(b(1))==0)
    evalc(blocks(12).code);
    assert(max(abs(p-[-45 0 45 -45]))<1e-12)
    % 清单在 evalc 内赋值。先声明 j，避免后续断言把它解释成虚数单位。
    j = [];
    evalc(blocks(13).code);
    assert(isequal(r,[-2 -0.5]) && all(interp1(x,y,r)==q) && ~any(y==q))
    assert(m(k)==0 && isnan(bad) && isequal(x(k:k+1),[1 3]) && all(z(k:k+1)==q))
    evalc(blocks(14).code);
    avg = d./h;
    assert(isequaln(avg,[6 NaN 8]) && 2*a+3+h(2)==7)
    evalc(blocks(15).code);
    assert(isequal(t,[-2 0 2 4]) && isequal(u,[1 -1 3 1]))
    evalc(blocks(16).code);
    assert(isequaln(q,[NaN 0 1 4 1 0 NaN]) && ~any(a & b) && b(x==0))
    assert(isequaln(y,[NaN NaN 0 sqrt(3) 0 NaN NaN]))
    evalc(blocks(17).code);
    assert(m==-2 && r==0.5 && all(a(1:2)==v(1:2)) && all(b(1:2)==v(1:2)))
    assert(max(abs(abs([a(3) b(3)]-v(3))-[2.2 0.2]))<1e-13)
    evalc(blocks(18).code);
    assert(all(x.*(x-3)==4) && isequal(x(ok),4) && isequaln(e,[NaN 0]))
    evalc(blocks(19).code);
    assert(isequaln(t,[NaN 0 3 NaN NaN]) && all(U(t(ok))==q(ok)))
    evalc(blocks(20).code);
    assert(a==7 && b==8 && isequal(j,[7 8]) && isequal(t(j),[3 3.5]))
    assert(u(a)==8 && u(b)>8 && all(u(1:a)<=8) && isempty(find(u>12,1)))
end
