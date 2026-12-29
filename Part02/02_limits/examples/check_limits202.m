function check_limits202(folder)
% 核对 2.2 的数值清单、函数图和两份日志。可选一个新的导出目录。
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
    restore = limits902_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_approach202();
    matchLog(assets,'approach202',logText)
    assert(numel(blocks)==46)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_approach202,@approach202_lab,'approach202',numericDir)
    matchLog(assets,'graph202',check_graph202(graphDir))
    disp('LIMITS202_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(source202,section202)
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    D = 0; L = 0; R = 0; S = 0; b = 0; d = 0;
    g = 0; h = 0; r = 0; x = 0; y = 0; z = 0;
    evalc(source202);
    switch section202
        case 1  % 从上一题的差商读出新问题
            assert(isnan(q(0)) && abs(L(end)-8*pi)<3e-7 && abs(R(end)-8*pi)<3e-7)
        case 2  % 同一步长对应两个实际输入
            assert(isnan(f(a)) && all(xl<a & xr>a) && all(L>1/4 & R<1/4) && all(diff(L-R)<0))
        case 3  % 只改横坐标为 2 的那一格
            assert(isnan(y(2)) && u(2)==1/4 && v(2)==1/2 && isequal(u([1 3]),v([1 3])))
        case 4  % 根式商为什么突然变成零
            assert(isequal(L,R) && R(end)==0 && S(end)==1/4 && abs(R(2)-S(2))<1e-12)
        case 5  % 查出第一次丢失差别的步骤
            assert(all(u>0) && v(3)>4 && w(3)==2 && v(4)==4)
        case 6  % 弧度和度数不能混用
            assert(isequal(L,R) && abs(R(end)-1)<2e-7 && abs(D(end)-pi/180)<1e-11)
        case 7  % 少显示几位会漏掉什么
            assert(R(end)>0 && round(R(end),3)==0 && abs(R(end)-2e-5)<1e-12)
        case 8  % 开关时刻的三种读数
            assert(isequal(find(u~=v),3) && v(3)==0 && u(3)==3.3)
        case 9  % 用两个分支和一个点值还原图
            assert(isequal(u,[0 3.3;3.3 1;3.3 3.3]))
        case 10  % 十进制步长会错过什么
            assert(all(diff(q)<0 & diff(p)<0) && all(abs(f(p))<1e-10) && all(abs(f(q)-1)<1e-10))
        case 11  % 越过指定高度
            assert(all(L==R) && all(diff(L)>0) && abs(R(end)/1e10-1)<1e-14)
        case 12  % 输入非零也会出现 Inf
            assert(all(h>0) && d(2)>0 && d(3)==0 && isfinite(r(1)) && all(isinf(r(2:3))))
        case 13  % 分母变号时先看分子
            assert(all(p(u)<0 & p(v)>0) && all(abs(q(v)-(v+2))<1e-11))
        case 14  % 在正切的极点两边取值
            assert(all(L>0 & R<0) && cos(a)~=0 && isfinite(tan(a)))
        case 15  % 只从定义域内靠近零
            assert(all(abs(diff(y)+log(10))<1e-12) && all(abs(z+(0:5))<1e-12))
        case 16  % 在正根两侧配对取值
            assert(all(L<0.5 & R>0.5) && all(diff(R-L)<0))
            assert(max(abs(L-(2-h)./(4-h)))<1e-11 && max(abs(R-(2+h)./(4+h)))<1e-11)
        case 17  % 在负根两侧检查商的符号
            assert(all(diff(L)>0 & diff(R)<0) && L(1)==5 && R(1)==-3)
            assert(max(abs(L-(1+2./h)))<1e-6 && max(abs(R-(1-2./h)))<1e-6)
        case 18  % 指数减一的两种算法
            assert(all(L<3 & R>3) && abs(R(end)-L(end))<0.001)
            assert(f(u)==0 && abs(expm1(3*u)/u-3)<1e-14)
        case 19  % 左右差商与六位小数
            assert(max(abs((L+R)/2-27-h.^2))<1e-9)
            assert(all((L+R)/2>27) && (L(1)+R(1))/2==27.25)
        case 20  % 从两侧计算对数割线的斜率
            assert(all(L>0.5 & R<0.5) && all(diff(L-R)<0))
            assert(abs(R(1)-log(1.5))<1e-15 && L(end)-R(end)<0.00026)
        case 21  % 负底数的奇次幂
            assert(all(L<5/9 & R>5/9) && R(end)-L(end)<3e-5)
            assert(all(diff(L)>0 & diff(R)<0))
        case 22  % 用一个大角检查弧度输入
            assert(abs(f(pi/6)-1/(2*sqrt(3)))<1e-14)
            assert(max(abs(L-R))<1e-14 && abs(R(end)-2.5)<2e-7)
        case 23  % 以 3 为底的指数增量
            assert(abs(f(-h(end))-log(3))<1e-6 && abs(f(h(end))-log(3))<1e-6)
            assert(f(u)==0 && abs(g(u)-log(3))<1e-14)
        case 24  % 改变指数和保持指数不变
            assert(all(diff(y)>0 & diff(z)<0 & diff(w)>0))
            assert(max(abs(exp(w)-y))<1e-14 && y(end)>0.99998 && z(end)<1e-10)
        case 25  % 把小数与科学记数法并排打印
            assert(all(y<0) && all(diff(y)>0) && abs(y(end))<2e-14)
            assert(round(y(3),6)==0 && y(3)~=0)
        case 26  % 从右侧检查分母
            assert(all(x>4 & d>0) && all(diff(y)>0) && y(1)==7)
            assert(max(abs(y-(1+3./h)))<1e-8)
        case 27  % 绝对值会改变左侧的商
            assert(all(d<0 & y<0 & z==-y) && all(diff(y)<0))
            assert(max(abs(y-(1-3./h)))<1e-8)
        case 28  % 分母平方后，两侧都为正
            assert(L(1)==25 && R(1)==49 && all(R>L))
            assert(max(abs([L.*h.^2-(3-h).^2 R.*h.^2-(3+h).^2]))<1e-10)
        case 29  % 用科学记数法比较大数的符号
            assert(all(L<0 & R>0) && all(diff(R-L)>0))
            assert(max(abs([L.*h.^5+sqrt(4-h) R.*h.^5-sqrt(4+h)]))<1e-10)
        case 30  % 先查真数再取对数
            assert(all(z>0 & y<0) && all(diff(y)<0) && ~any(valid))
            assert(max(abs(z-h./(sqrt(4+h)+2)))<1e-14)
        case 31  % 在零点右侧跟踪正弦和对数
            assert(all(s>0) && all(diff(y)<0) && abs(y(end)+8.5172)<0.0001)
            assert(z<0 && abs(z+1)<1e-14)
        case 32  % 在右侧检查 2 sec(x)/x
            assert(all(c<0 & y<0) && all(diff(y)<0) && abs(z)<1e-15 && z~=0)
            assert(max(abs((2*sec(x)./x)./y-1))<1e-14)
        case 33  % 余切的分子和分母
            assert(all(s<0 & c>0 & y<0) && all(diff(y)<0))
            assert(max(abs(x.*cot(x)./y-1))<1e-14)
        case 34  % 先求平方再检查展开式
            assert(all(L<0 & R<0) && all(diff(L)<0 & diff(R)<0))
            assert(u>2 && u^2-4*u+4==0 && (u-2)^2>0)
        case 35  % 检查两个因子中哪一个接近零
            assert(all(a>4 & b<0 & y<0) && all(diff(y)<0))
            assert(abs(y(2)+720)<3 && abs(h(end)*y(end)+7.2)<0.001)
        case 36  % 拆开对数项与倒数项
            assert(all(a<0 & b>0 & y<-b) && all(diff(y)<0))
            assert(all(f(-x)==y) && abs(y(3)+203.2188758248682)<1e-11)
        case 37  % 减去负数使结果增大
            assert(all(x>0 & x<1 & a>0 & b<0 & y>a))
            assert(all(diff(y)>0) && y(end)>30009 && y(end)<30010)
        case 38  % 从两侧接近分母的零点
            assert(all(diff(L)<0 & diff(R)>0) && all(abs((1-L).*h-3)<1e-10) && all(abs((R-1).*h-3)<1e-10))
        case 39  % 用相同的间隔比较立方分母的两侧
            assert(all(diff(L)<0 & diff(R)>0) && all(abs(h.*L+1./(12-6*h+h.^2))<1e-11))
            assert(all(abs(h.*R-1./(12+6*h+h.^2))<1e-11))
        case 40  % 核对余弦差与平方之商
            assert(all(diff(f(h))<0) && abs(f(h(end))+4)<1e-7)
        case 41  % 用对数计算变底数的幂
            assert(all(diff(f(-x))<0) && all(diff(f(x))>0) && all(abs(f([-1 1]*x(end))-exp(2))<2e-7))
            assert(f(-x(end))>exp(2) && f(x(end))<exp(2))
        case 42  % 分两批检查小偏移
            assert(all(f(a)>0) && all(f(b)<0) && abs(f(b(end))+1/5000)<5e-9)
        case 43  % 跟踪正切值与一次项相减的结果
            assert(abs(y(4)-8/3)<1e-5 && d(end)==0 && x(end)^3>0 && y(end)==0)
        case 44  % 从反正弦的主值补齐四个位置
            assert(all(abs(cos(z))<1e-14) && all(abs(L)>300 & abs(R)>300) && all(L.*R<0))
            assert(isequal(sign(L),[-1 1 1 -1]))
        case 45  % 比较两列输入对应的 tan(2./x)
            assert(all(diff(a)<0 & diff(b)<0) && all(a>b & b>0))
            assert(all(abs(f(a))<1e-10) && all(abs(f(b)-1)<1e-10))
        case 46  % 保留离速度上界的相对距离
            assert(all(diff(r)>0) && abs(g(1)-r(1))<1e-12 && isinf(g(end)) && isfinite(r(end)))
            assert(b(end)==1 && abs(r(end)*sqrt(2e-18)-1)<1e-12)
    end
end
