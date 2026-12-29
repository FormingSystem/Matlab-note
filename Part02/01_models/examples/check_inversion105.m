function check_inversion105(folder)
% 复核 1.5 的两份日志、36 段数值清单和 8 张函数图。可选一个新的导出目录。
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
    [blocks,~,logText] = check_inverse105();
    matchLog(assets,'inverse105',logText)
    checkNumbers(blocks)
    check_data_lab(@check_inverse105,@inverse105_lab,'inverse105',numericDir)
    matchLog(assets,'graph105',check_graph105(graphDir))
    disp('INVERSION105_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumbers(blocks)
    % 对照未舍入结果、原始下标与分支，不能只比格式化回显。
    evalc(blocks(1).code);
    assert(k==4 && x(k)==1 && all(w==0) && ~any(u==2))
    evalc(blocks(2).code);
    assert(isequal(k,[2 3 5]) && isequal(unique(t(k)),[1 3]))
    evalc(blocks(3).code);
    assert(isequal(x(p==1),1) && isequal(x(q==1),[-1 1]))
    evalc(blocks(4).code);
    assert(all(abs(g(f(x))-x)<1e-13) && all(abs(f(g(y))-y)<1e-13))
    evalc(blocks(5).code);
    assert(isequal(sqrt(y),abs(x)) && isequal(-sqrt(y),-abs(x)))
    evalc(blocks(6).code);
    assert(isequal(ok,[false true true true true]) && isnan(x(1)))
    assert(isequal(u(ok),back(ok)) && isequal(x(ok),[-2 -1 2 7]))
    evalc(blocks(7).code);
    assert(max(abs(2.^u-x))<1e-12 && max(abs(10.^v-x))<1e-12)
    evalc(blocks(8).code);
    assert(isequal(x,r) && F(1)==0 && E(1)==0 && p(1)==-Inf)
    assert(E(5)==4 && p(5)==3 && F(5)==0.5 && abs(imag(p(end))-pi/log(2))<1e-13)
    [frac,power2] = log2(2^1023);
    assert(frac==0.5 && power2==1024 && isinf(frac*2^power2))
    evalc(blocks(9).code);
    assert(isequal(find(ok),3:5) && isequal(y(ok),[-1 0 3]) && all(isnan(y(~ok))))
    evalc(blocks(10).code);
    assert(isequal(u,v) && abs(log2(a+b)-log2(a)-log2(b))>1)
    evalc(blocks(11).code);
    assert(max(abs(exp(u)-x))<1e-14 && max(abs(log(exp(t))-t))<1e-14)
    evalc(blocks(12).code);
    assert(abs(log(3*x)-2)<1e-13 && abs(exp(4-2*y)-12)<1e-13)
    evalc(blocks(13).code);
    assert(isequal(t,[-1 1 2]) && all(isnan(a(~ok))) && all(abs(a(ok)-b(ok))<1e-13))
    assert(real(wrong)==b(2) && abs(imag(wrong)-2*pi)<1e-14)
    evalc(blocks(14).code);
    assert(isequal(size(y),[6 1]) && isequal(find(ok),[1;2]))
    assert(all(abs(y(ok)-[3;-3])<1e-13) && all(isnan(y(~ok))))
    evalc(blocks(15).code);
    assert(a(end)==0 && b(end)==u(end) && isinf(p*p) && isfinite(log(p)+log(p)))
    evalc(blocks(16).code);
    assert(k==71 && exp(x(k-1))<1000 && exp(x(k))>1000 && c>x(k-1) && c<x(k))
    assert(v(1)==Inf && isequal(find(v>2),[1 2]) && isequal(find(hit),2))
    evalc(blocks(17).code);
    assert(abs(tau*log(2)-1)<1e-14 && A==8 && max(abs(V(t)-v))<1e-13)
    assert(isequal(find(ok),2:4) && all(isnan(s(~ok))) && all(abs(s(ok)-[0 1 2])<1e-13))
    evalc(blocks(18).code);
    assert(a==5 && b==6 && v(a)==4 && v(b)<4 && t(b)==2.5)
    evalc(blocks(19).code);
    assert(max(abs(b-[-90 -30 0 30 90 30 -30]))<1e-12)
    evalc(blocks(20).code);
    assert(max(abs(b-[60 0 60 180 60]))<1e-12)
    evalc(blocks(21).code);
    assert(all(abs(v(ok)-w(ok))<1e-13) && isnan(v(end)) && ~isreal(asin(1.01)))
    evalc(blocks(22).code);
    assert(all(abs(a)<pi/2) && max(abs(cos(a)-b))<1e-14)
    evalc(blocks(23).code);
    assert(isnan(b(6)) && isequal(b(3:5),[90 180 270]))
    assert(abs(b(2)-b(1)-180)<1e-13)
    assert(all(abs(r(ok).*cosd(b(ok))-X(ok))<1e-12))
    assert(all(abs(r(ok).*sind(b(ok))-Y(ok))<1e-12))
    evalc(blocks(24).code);
    assert(max(abs(a-[-30 -90 90 30]))<1e-12 && max(abs(b-[120 180 0 60]))<1e-12)
    assert(acotd(0)==90 && acotd(-0.0)==-90 && all(c(u<0)<0))
    evalc(blocks(25).code);
    assert(all((a>0 & a<=90) | (a>180 & a<=270)))
    assert(all((b>=0 & b<90) | (b>=180 & b<270)))
    assert(all(c>0 & c<180) && max(abs(err),[],'all')<1e-12)
    evalc(blocks(26).code);
    assert(isequal(u(v==5),[2 7]) && ~any(v==7))
    evalc(blocks(27).code);
    assert(isequal(g(f(x)),[-1 2 -1]) && isequal(f(g(y)),y))
    evalc(blocks(28).code);
    assert(isequal(y.^2-2,x))
    evalc(blocks(29).code);
    assert(isequal(x(q & ~p),-3) && all(abs(a(p)-b(p))<1e-12))
    evalc(blocks(30).code);
    assert(isequal(y>=2,x<=1/16))
    evalc(blocks(31).code);
    assert(nnz(ok)==1 && abs(x(ok)-3)<1e-12 && abs(y(ok)-log(6))<1e-12)
    evalc(blocks(32).code);
    assert(isinf(a(2)) && b(2)==800 && abs(a(1)-b(1))<1e-13)
    evalc(blocks(33).code);
    assert(abs(hit-2*log(10))<1e-13 && k==11 && t(k-1)<hit && t(k)>hit)
    evalc(blocks(34).code);
    assert(max(abs(theta-[210 330]))<1e-12 && all(abs(sind(theta)-u)<1e-13))
    assert(isequal(unique(mod([-90 270],360)),270))
    evalc(blocks(35).code);
    assert(isequal(b,[135 90 45]) && all(abs(cotd(b)-u)<1e-12))
    evalc(blocks(36).code);
    assert(max(abs(g(f(x))-x))<1e-13 && max(abs(f(g(y))-y))<1e-13)
end
