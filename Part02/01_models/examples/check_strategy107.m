function check_strategy107(folder)
% 复核解题专题的两份日志、20 段数值清单和 6 张函数图。可选一个新的导出目录。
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
    [blocks,~,logText] = check_solve107();
    matchLog(assets,'solve107',logText)
    checkNumbers(blocks)
    check_data_lab(@check_solve107,@solve107_lab,'solve107',numericDir)
    matchLog(assets,'graph107',check_graph107(graphDir))
    disp('STRATEGY107_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumbers(blocks)
    % 按清单次序检查原值。日志的显示位数不足以判断根的位置或误差。
    % 下列名字由求值的清单赋值，预先声明以区分函数调用和变量索引。
    F = []; f = []; y = []; n = [];
    evalc(blocks(1).code);
    assert(a==7 && b==8 && t(a)==3 && u(a)==8 && u(b)>8)
    assert(all(u<12) && numel(u)==11)
    evalc(blocks(2).code);
    assert(isequal(size(u),[1 5]) && d(2)<0 && d(3)>0 && ~any(d==0))
    assert(find(u>8,1)==3 && t(3)==1)
    evalc(blocks(3).code);
    root = fzero(F,[0.5 1]);
    assert(F(a)<0 && F(b)>0 && b-a==2/256 && b-a<=tol)
    assert(root>a && root<b && abs(W(root)-8)<1e-12)
    % 改门限，让第一轮命中计算中点，另查端点与越界。
    evalc(blocks(4).code);
    assert(isequal(inside,[false true false]) && L(1)==0 && M(2)==0)
    assert(all(R~=0) && R(3)<0)
    midCode = strrep(blocks(3).code,'-8;','-W(1);');
    evalc(midCode);
    assert(a==1 && b==1)
    evalc(blocks(5).code);
    assert(isequal(ok,[true true false]) && isreal(d) && D(3)<0)
    evalc(blocks(6).code);
    assert(isequal(a,[8 7]) && isequal(b,[6 7]))
    assert(all(2*(a+b)==P) && isequal(a.*b,A(ok)))
    assert(all(abs(hypot(a,b)-d(ok))<1e-12))
    evalc(blocks(7).code);
    assert(all(sum([L;M;R],1)==1) && isequal(f,y))
    assert(isequal(x(f<3),[1 2 3]))
    overlap = x>=1 & x<=3;
    assert(sum(L+overlap+R==2)==1 && overlap(x==3))
    evalc(blocks(8).code);
    assert(all(f<=3) && ~any(f<2) && isequal(x(f<=2),[1 2 3]))
    evalc(blocks(9).code);
    assert(abs(r-0.6)<1e-14 && abs(r-p)<1e-14)
    assert(abs(1/(1/6+100/2)-6/301)<1e-14)
    evalc(blocks(10).code);
    assert(isequal(ok,[false false true true]) && all(isnan(r(1:2))))
    assert(r(3)==0 && abs(r(4)-6/7)<1e-14 && p(1)==2 && isinf(p(2)))
    evalc(blocks(11).code);
    assert(isequal(ok,[true false false]) && a==12 && b==5)
    assert(A(2)>0 && D(2)<0 && A(3)==0 && D(3)>0)
    many = strrep(blocks(11).code,'[13 12 17]','[13 15 17]');
    printed = evalc(many);
    assert(isequal(ok,[true true false]) && numel(a)==2)
    values = sscanf(printed,'%f');
    paired = reshape(values(13:end),4,[]);
    assert(isequal(paired(3:4,:),[34 34;13 15]))
    assert(all(abs(paired(1,:).*paired(2,:)-A(ok))<1e-3))
    evalc(blocks(12).code);
    assert(isequal(x,[-2 0 2 4]) && all(f==1) && isequal(v,[-1 5]))
    assert(all(abs(abs([-4 6]-1)-2)==3))
    evalc(blocks(13).code);
    assert(isequal(in,logical([1 1 0 1 0])) && isequal(in,m<=2))
    [xx,yy] = meshgrid(-3:3,-2:2);
    assert(nnz(max(abs(xx),2*abs(yy))<2)==3 && xx(2,6)==2 && yy(2,6)==-1)
    evalc(blocks(14).code);
    assert(isequal(x(~in),[0 0.5 1]) && isequal(x(ok),[-1 2]))
    evalc(blocks(15).code);
    assert(numel(u)==12 && numel(v)==13 && all(p==0))
    assert(abs(sum(u))<1e-14 && abs(sum(v)-0.5)<1e-14)
    evalc(blocks(16).code);
    assert(isequal(t,[2 1]) && sum(s)/sum(t)==40 && mean(v)==45)
    assert(sum(v.*h)==90 && sum(v.*h)/sum(h)==mean(v))
    evalc(blocks(17).code);
    assert(isequal(L-R,2*x.*(x+1)) && isequal(x(L==R),[-1 0]))
    f = @(z) 2*z;
    assert(all(f(g(x)+h(x))==f(g(x))+f(h(x))))
    evalc(blocks(18).code);
    assert(isequal(s,[3 8 15 24 35]) && isequal(s,p) && sum(3:2:201)==10200)
    evalc(blocks(19).code);
    assert(isequal(y,p) && a==4 && b==5 && n(a)==3 && n(b)==4)
    evalc(blocks(20).code);
    assert(isnan(first) && y(end)==7.875)
    n = 0:10;
    firstHigh = [0 NaN 10];
    for i = 1:numel(start)
        z = start(i);
        for k = 1:10
            z(k+1) = (z(k)+8)/2;
        end
        assert(isequal(z,8+(start(i)-8)*2.^(-n)))
        j = find(z>q(i),1);
        if isnan(firstHigh(i))
            assert(isempty(j))
        else
            assert(isscalar(j) && n(j)==firstHigh(i))
        end
    end
end
