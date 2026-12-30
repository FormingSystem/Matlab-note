function [blocks,outputs,logText] = check_linear310a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '第一行给出切点的纵坐标和斜率。后两行在同一个横坐标上比较直线与曲线。'
        '第一行数据用于检查基点。最后一行，直线已经穿过横轴，指数函数仍为正。'
        '末两行的第一列都是零。分数次幂的虚部非零，作为对照的复数虚部为零。'
        '第二行用弧度增量和完整的斜率。第三行故意漏掉内层导数，再与末行比较。'
        '第一列是输入，平方根号内的数是四减去这一列。末列为切线值减去根式值。'
        '两行的输入互为相反数，末列都是正数。切线在这两处都高于曲线。'
        '上下两个边界的误差大小相同，方向相反。末行检查刚越过正边界的位置。'
        '前两个边界都在负一左侧。末行检查四个边界的绝对误差是否都足够接近限值。'
        '首行是根式的定义域端点。第二行与第四行才是满足误差要求的两个边界。'
        '首末两行是负、正边界。中间一行核对基点。再往右移一点，误差超出限值。'
        '同一负斜率乘以方向相反的两个增量，得到的两个微分符号也相反。'
        '末行在半圆端点处，函数值存在，但不能用有限斜率计算微分。'
        '两次读到的分子相同。分母的平方变为四倍，微分的大小减至四分之一。'
        '第一项接近零，第二项决定方向。最后一行是误把一度按一弧度计算的结果。'
        '原式分母均非零。中间一行证实微分为零，末行给出的实际增量却为负。'
        '两侧差商分别靠近两个不同的数。末行的对称差商为零，不能当作导数。'
        '第三个角的余弦为负。末行单独检查对数结果的存储方式。'
        '中间列后两行的指数为正，末行出现 NaN。右列改用非正指数，末行得到非零的次正规数。'
    };
    expected = {
        'b = 1.0 m = 7.0 L = 1.700 f = 1.651'
        'x L f 0.00 1.0000 1.0000 0.05 0.9000 0.9048 0.60 -0.2000 0.3012'
        'b = -3.0 m = 0.037037 L = -2.962963 f = -2.962496 isreal imag 0 2.598076 0 0.000000'
        'b = 0.866025 m = 1.50 L = 0.892205 bad = 0.874752 f = 0.891007'
        'x L L-f 0.40 1.90000 0.0026334 0.04 1.99000 0.0000251'
        'x L L-f -1.20 1.90000 0.0054635 1.20 2.10000 0.0046209'
        'x L-f -0.36582974 -0.10000000 0.36582974 +0.10000000 outside = 1'
        'x L-f -1.50563910 +0.10000000 -1.49452555 -0.10000000 -0.16199537 -0.10000000 0.20652092 -0.10000000 residual ok = 1'
        'x L-f -0.25000000 +0.75000000 -0.18446733 +0.10000000 0.00000000 +0.00000000 0.33883461 +0.10000000'
        'x L-f -0.71181155 +0.10000000 0.00000000 +0.00000000 0.71181155 -0.10000000 outside = 1'
        'm = -3.0 dx dy -0.02 +0.06 +0.02 -0.06'
        't ok dy 0 1 0.00000 2 1 0.08944 3 0 NaN'
        'u top dy 0.0 -5.0 -0.2000 0.5 -5.0 -0.0500'
        'p = 0.000000 q = -0.822467 dy = -0.0143548 one radian = -0.8224670'
        'den = -1.00 -0.99 zero dy = 1 change = -0.010101'
        'h slope -0.010 -0.7071038 -0.001 -0.7071068 +0.001 +0.7071068 +0.010 +0.7071038 central = 0.0'
        'theta_rad ok dy 0.0000 1 0.00000 0.7854 1 -0.01000 3.1416 0 NaN real log = 0'
        'x direct dy -1 2.0999e-02 2.0999e-02 0 5.0000e-02 5.0000e-02 1 2.0999e-02 2.0999e-02 360 NaN 4.0645e-314'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'linear310a.m'),notes,expected, ...
        '第二篇 3.10　线性近似与微分　练习 U01～U18',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('LINEAR310A_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [a,b,bad,central,delta,dt,dtheta,du,dx,dy] = deal([]);
    [e,err,f,g,h,hi,k,L,lo,m,p,q,r,s,slope] = deal([]);
    [t,theta,tol,top,u,v,w,x,y,z,ok] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(m==7 && b==1 && L(a)==f(a))
            near(L(q)-f(q),5*(q+1)^2-(q+1)^3)
            assert(b+m*(a+a)==-13)
        case 2
            near(L(q),[1 0.9 -0.2])
            assert(f(q(3))>0 && L(q(3))<0 && f(q(1))==L(q(1)))
        case 3
            near([b^3 m*27 L(-26)],[-27 1 -80/27])
            assert(~isreal(w) && ~isreal(z) && imag(z)==0 && isreal(nthroot(a,3)))
            near(imag(w),3*sqrt(3)/2)
        case 4
            near([b m L],[sqrt(3)/2 1.5 sqrt(3)/2+pi/120])
            assert(abs(L-sind(63))<abs(bad-sind(63)))
        case 5
            near(y.^2,4-x)
            near(err,(y-2).^2/4)
            assert(err(1)>err(2) && err(2)>0 && y(1)<y(2))
        case 6
            near(y.^3,8+x)
            near(err,(y-2).^2.*(y+4)/12)
            assert(all(err>0) && err(1)>err(2))
            z = [-72 -133];
            near(2+z/12-nthroot(z+8,3),[0 -49/12])
        case 7
            near(tan(2*b-[ -tol tol ]),2*b)
            assert(r>0 && e(r-1e-5)<tol && e(r+1e-5)>tol)
        case 8
            assert(b(1)<-1.5 && b(2)>-1.5 && b(2)<-1)
            assert(b(3)>-1 && b(3)<0 && b(4)>0)
            near(e(b),[0.1 -0.1 -0.1 -0.1])
            assert(all(g(b+[1 -1 1 -1]*1e-5)<0))
            assert(all(g(b+[-1 1 -1 1]*1e-5)>0))
            assert(all(g([-1.5 0])<0) && g(-1.2)>0)
            assert(all(g([-1.55 -1.45])>0) && all(g([-1.51 -1.49])>0))
        case 9
            near((1+[lo hi]-0.1).^4,1+4*[lo hi])
            assert(lo>-0.25 && lo<0 && hi>0 && e(-0.25)>0.1)
            assert(all(g([lo-1e-5 hi+1e-5])>0) && all(g([lo+1e-5 hi-1e-5])<0))
        case 10
            near(e(q),[0.1 0 -0.1])
            near(e(q),tanh(q)-q)
            assert(r>0 && abs(e(r-1e-5))<0.1 && abs(e(r+1e-5))>0.1)
        case 11
            near(dy,[0.06 -0.06])
        case 12
            assert(isequal(ok,[true true false]) && isnan(dy(3)))
            near(dy(1:2),[0 sqrt(5)/25])
        case 13
            near(top,[-5 -5])
            near(dy,[-0.2 -0.05])
        case 14
            near([p q dy],[0 -pi^2/12 -pi^3/2160])
        case 15
            assert(dy==0 && g(x)~=0 && g(x+dx)~=0)
            near(delta,-1/99)
        case 16
            assert(central==0 && all(sign(slope)==sign(h)))
            near(f(h).^2,1-cos(h))
            assert(abs(slope(2)+1/sqrt(2))<1e-7 && abs(slope(3)-1/sqrt(2))<1e-7)
        case 17
            assert(isequal(ok,[true true false]) && isnan(dy(3)))
            near(dy(1:2),[0 -0.01])
            assert(~isreal(log(cos(pi))) && cos(pi/2)>0)
            near(imag(log(cos(pi))),pi)
        case 18
            near(dy(1:3),[0.05/cosh(1)^2 0.05 0.05/cosh(1)^2])
            assert(isnan(bad(4)) && isinf(p(4)) && dy(4)>0 && dy(4)<realmin)
            assert(exp(-800)==0 && abs(dy(4)/exp(-720)-0.2)<1e-9)
    end
end

function near(v,w)
    assert(isequal(size(v),size(w)) && max(abs(v-w))<1e-11)
end
