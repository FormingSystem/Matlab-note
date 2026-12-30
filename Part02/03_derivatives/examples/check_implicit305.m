function [blocks,outputs,logText] = check_implicit305()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '输入数组的每一列给出一个点。打印后每行对应一个点。前两点都在圆上，第三点的残差为负。'
        'ok 为 1 时才开方。两端的上下支给出同一点。域外保留 NaN。'
        '横坐标固定为 2。三笔纵坐标各自代回，浮点残差的绝对值接近零。'
        '两条切线斜率异号。b 为纵截距，err 检查代回求导关系后的左端。'
        'rule 用显式公式，check 用同一支上的中心差商。上下两支分别检验。'
        'on 检查原方程，vert 标出竖直切线。最后两行斜率都未填，原因不同。'
        '原点两系数都为零。不能拿它当成一般的水平或竖直切点。'
        '理论上 A 为零。回显中的微小偏差来自浮点舍入。再核对原式和 B 非零。'
        'A 固定纵坐标，B 固定横坐标。差商趋向负 24 和 30。'
        'miss 漏掉余弦因子的导数项。原点读不出区别，第二点能检出。'
        '沿候选直线平移。good 趋于零，bad 仍有偏差。回显已除以水平增量并取绝对值。'
        '三行对应三个纵坐标。第 3 行第 1 列正好落在椭圆上。'
        '切向量和法向量的点积为零。两条直线的斜率分别为负四分之一和 4。'
        '前两行的横坐标相同。上支向下弯，下支向上弯。最后一行在正上方。'
        '始终在上支取点。步长太小时，相近数相减会失去有效数字。'
        '方阵的对角元素对应题设两点。转成同长列向量后，逐行给出原式残差和斜率。'
        'mixed 左点落在下支。upper 三点都取上支。factor 比较相邻两次错误结果的绝对值。'
    };
    expected = {
        'x y F 3 4 0 3 -4 0 3 3 -7'
        'x ok upper lower -6 0 NaN NaN -5 1 0 -0 3 1 4 -4 5 1 0 -0 6 0 NaN NaN'
        'y abs(F) -4.44949 1.4e-14 0.44949 3.6e-15 4.00000 0.0e+00'
        'y slope b err 4 -0.750 6.25 0 -4 0.750 -6.25 0'
        'rule check up -0.75000 -0.75000 dn 0.75000 0.75000'
        'x y on vert slope 3 4 1 0 -0.75 0 5 1 0 -0 5 0 1 1 NaN 3 3 0 0 NaN'
        'x y A B m 4.5 4.5 20.25 20.25 -1 2 4 -24 30 0.8 0 0 0 0 NaN'
        'x y 3.779763 4.762203 abs(F) 0.00e+00 abs(A) 7.11e-15 B 34.017868'
        'h A B 0.1 -23.99000 30.01000 0.01 -23.99990 30.00010 0.001 -24.00000 30.00000'
        'abs(F) slope miss 0.0e+00 -0.50000 -0.50000 8.5e-17 -0.19157 -0.50000'
        'h good bad 0.1 0.03031 0.53991 0.01 0.00301 0.60901 0.001 0.00030 0.61607'
        'size 3 by 4 x=-1 y=1 F=0 0 -1 0 3 -4 -5 -4 -1 0 -1 0 3'
        't = [8 -2] n = [2 8] dot = 0 slopes = -0.25 4'
        'x y m q 1 2.00 -0.125 -0.39844 1 -2.00 0.125 0.39844 0 2.03 -0.000 -0.00000 err 0.0e+00'
        'h d2 abs(err) 0.1 -0.40023 1.79e-03 0.01 -0.39846 1.78e-05 0.001 -0.39844 1.78e-07 1e-09 0.00000 3.98e-01'
        '0 7 -7 0 x y F slope 3 4 0 -0.75000 4 -3 0 1.33333'
        'h mixed upper 0.5 -8.0 0.944272 0.25 -32.0 0.984845 0.125 -128.0 0.996124 factor 4 4'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'implicit305.m'),notes,expected, ...
        '第二篇 3.5　隐函数求导法',nargout~=1,here);
    if nargout ~= 1
        verifyRules()
        fprintf('IMPLICIT305_OK sections=%d\n',numel(blocks))
    end
end

function verifyRules()
    % 配对错误会形成方阵。转为列向量后再检查长度和残差。
    x = [4 0 -3]; y = [3;5;4];
    F = @(x,y) x.^2+y.^2-25;
    r = F(x,y);
    assert(isequal(size(r),[3 3]) && all(diag(r)==0) && r(1,2)~=0)
    assert(all(F(x(:),y(:))==0) && F(3,3)~=0)
    assert(isequal(-x(:)./y(:),[-4/3;0;3/4]))
    assert(F(5,0)==0 && F(5.1,0)>0)
    % 直接对实分支取样核对圆的斜率，分母接近零时另查端点。
    u = @(z) sqrt(25-z.^2);
    z = [3 -1 4.9];
    h = 1e-5;
    assert(max(abs((u(z+h)-u(z-h))/(2*h)+z./u(z)))<1e-7)
    % 叶形线另用穿过原点的直线 y=t*x 求交，核对切线和水平点。
    fx = @(t) 9*t./(1+t.^3);
    fy = @(t) t.*fx(t);
    t = [1 2 nthroot(2,3)];
    v = fx(t); w = fy(t);
    assert(max(abs(v.^3+w.^3-9*v.*w))<1e-12)
    d = (fy(t+h)-fy(t-h))./(fx(t+h)-fx(t-h));
    assert(max(abs(d-[-1 0.8 0]))<1e-8)
    assert(abs(v(3)^3-54)<1e-11 && abs(3*w(3)^2-9*v(3))>30)
    % 固定各坐标分别检验三角关系两个系数。错式在零点恰好通过。
    F = @(x,y) sin(x+2*y)-y.^2.*cos(x);
    x = [0 pi/2 -pi/2]; y = [0 pi/4 -pi/4];
    assert(max(abs(F(x,y)))<1e-13)
    a = (F(x+h,y)-F(x-h,y))/(2*h);
    b = (F(x,y+h)-F(x,y-h))/(2*h);
    correct = [-0.5 (pi^2/16-1)/2 (-pi^2/16-1)/2];
    assert(max(abs(-a./b-correct))<1e-8 && abs(correct(2)+0.5)>0.3)
    [X,Y] = meshgrid(-1:2,-1:1);
    Z = X.^2+4*Y.^2-5;
    assert(isequal(Z,[0 -1 0 3;-4 -5 -4 -1;0 -1 0 3]))
    assert(dot([8 -2],[2 8])==0)
    % 上下支的二阶差分交叉复算，对照混入异支的反例。
    h = 1e-4; f = @(z) (17-z.^4).^(1/4);
    x = [-1 0 1 1.5];
    q = (f(x+h)-2*f(x)+f(x-h))/h^2;
    assert(max(abs(q+51*x.^2./f(x).^7))<2e-6)
    assert(abs(-q(3)-51/128)<1e-6)
    h = 2.^(-1:-1:-7); u = sqrt(1+h.^2);
    bad = (-u-2+u)./h.^2;
    assert(all(abs(bad.*h.^2+2)<1e-12))
    assert(max(abs(bad(2:end)./bad(1:end-1)-4))<1e-10)
    assert(max(abs((2*u-2)./h.^2-2./(1+u)))<1e-10)
end
