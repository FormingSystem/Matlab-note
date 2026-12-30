function [blocks,outputs,logText] = check_implicit305a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '每行先看原式残差 F，再看隐导数和显函数的中心差商。负数开实奇次根用 nthroot。'
        '在 x = 4 时两题都经过同一个点，第一条曲线正在下降，第二条正在上升。'
        '先看 F 两行是否都接近零。后两列是公式和原式差分之比给出的斜率，第二条曲线较陡。'
        'I07 对四次项 2x²y² 求导，I08 对三次项 −2xy² 求导。两题都用乘积法则。'
        '先确认第一题的分母不为零。第二题的指数为零，指数函数值为 1，不能把整项删去。'
        '两式都经过原点。第二题的 sin(y) 在此为零，含 cos(y) 的项仍保留下来。'
        '同一对弧度输入。第一题的和角产生 1 加斜率，第二题的差角产生 1 减斜率。'
        '第一行的水平切线来自 A 为零而 B 不为零。第二行的圆周率因子来自角对 y 的变化率。'
        'I17 比较两个指数值。I18 中 sin(πx) 在 x = 1 处的导数为 −π。sin(π) 是常数。'
        '第一式关于 x 和 y 对称，第二式根号内 y 的平方乘了 3。两条曲线在同一点的斜率不同。'
        '第一行指数为零，第二行的角为 π/3。后两列从公式和原式差分独立核对。'
        '第一行在 x = 1 处求导。第二行要先用 x = 0 求出 g(0)，再用它计算导数。'
        '两行都求 dx/dy。分子沿 y 方向取差，分母沿 x 方向取差，与前面的次序相反。'
        '在原点核对原式残差和斜率。斜率不同，尽管两条切线都有零截距。'
        '第一条线的斜率为负，第二条为正。在同一给定点检查两条切线的方向。'
        '在同一点上双曲线的斜率为正，椭圆的斜率为负。要写直线方程还要用给定点。'
        '两行来自不同点。第一行在纵轴上向右上方倾斜，第二行在右侧上支向右下方倾斜。'
        '两行的斜率理论值都为零。看清两个切点的纵坐标，水平切线的高度不同。'
    };
    expected = {
        'F dy/dx check I01 0.0e+00 2.6667 2.6667 I02 0.0e+00 -1.4000 -1.4000'
        'F dy/dx check I03 0.0e+00 -0.2500 -0.2500 I04 0.0e+00 0.1250 0.1250'
        'F dy/dx check I05 0.0e+00 0.8000 0.8000 I06 0.0e+00 10.0000 10.0000'
        'F dy/dx check I07 0.0e+00 -1.0000 -1.0000 I08 0.0e+00 1.2500 1.2500'
        'F dy/dx check I09 0.0e+00 -0.5000 -0.5000 I10 0.0e+00 0.2500 0.2500'
        'F dy/dx check I11 0.0e+00 1.0000 1.0000 I12 0.0e+00 1.5000 1.5000'
        'F dy/dx check I13 -2.2e-16 -1.0000 -1.0000 I14 0.0e+00 1.0000 1.0000'
        'F dy/dx check I15 0.0e+00 -0.0000 0.0000 I16 -6.1e-17 -1.2732 -1.2732'
        'F dy/dx check I17 0.0e+00 -0.3556 -0.3556 I18 1.1e-16 1.0283 1.0283'
        'F dy/dx check I19 0.0e+00 -1.0000 -1.0000 I20 0.0e+00 -3.0000 -3.0000'
        'F dy/dx check I21 0.0e+00 0.5000 0.5000 I22 2.2e-16 -4.6276 -4.6276'
        'F dy/dx check I23 0.0e+00 -1.2800 -1.2800 I24 0.0e+00 -0.8415 -0.8415'
        'F dx/dy check I25 0.0e+00 3.0000 3.0000 I26 -2.2e-16 0.7014 0.7014'
        'F dy/dx check I27 0.0e+00 2.0000 2.0000 I28 -4.4e-16 3.7321 3.7321'
        'F dy/dx check I29 4.4e-16 -1.4142 -1.4142 I30 1.8e-15 5.6569 5.6569'
        'F dy/dx check I31 0.0e+00 0.5714 0.5714 I32 0.0e+00 -0.3846 -0.3846'
        'F dy/dx check I33 0.0e+00 1.0000 1.0000 I34 1.4e-14 -0.3440 -0.3440'
        'F dy/dx check I35 2.1e-14 -0.0000 -0.0000 I36 0.0e+00 0.0000 0.0000'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'implicit305a.m'),notes,expected, ...
        '第二篇 3.5　隐函数求导法　I01～I36',nargout~=1,here);
    if nargout ~= 1
        verifyRules(blocks)
        fprintf('IMPLICIT305A_OK sections=%d\n',numel(blocks))
    end
end

function verifyRules(blocks)
    theory = [8/3 -7/5 -1/4 1/8 4/5 10 -1 5/4 -1/2 1/4 1 3/2 -1 1 0 -4/pi ...
        -3/(3+2*exp(1)) (pi+2)/5 -1 -3 1/2 -1-2*pi/sqrt(3) -32/25 -sin(1) ...
        3 (pi-2)/(2*pi/sqrt(3)-2) 2 2+sqrt(3) -sqrt(2) 4*sqrt(2) 4/7 ...
        -5/13 1 -2*sqrt(5)/13 0 0];
    for i = 1:numel(blocks)
        verifyPair(blocks(i).code,i,theory(2*i-1:2*i).')
    end
    % I03 平方所得延拓在 x > 16 时不再满足原式。
    u = 25; v = (4-sqrt(u))^2/4;
    assert(v==1/4 && sqrt(u)+2*sqrt(v)==6)
    % I09 通分多出原点。I20 两边平方多出异号点。
    u = 0; v = 0;
    assert(u^2==(2-v^2)*(u+2*v) && ~isfinite(u^2/(u+2*v)))
    u = 2; v = -2;
    assert((u*v)^2==u^2+3*v^2 && u*v~=sqrt(u^2+3*v^2))
    % I35 在原点两系数同时为零，不能套用水平切线判据。
    u = 0; v = 0;
    assert(4*u*(u^2+v^2-8)==0 && 4*v*(u^2+v^2+8)==0)
end

function verifyPair(code,n,target)
    evalc(code);
    assert(isequal(size(r),[2 1]) && isreal(r) && all(abs(r)<1e-11))
    assert(isequal(size(p),[2 1],size(q)) && isreal(p) && isreal(q))
    assert(all(abs(p-target)<1e-12) && all(abs(q-target)<1e-7))
    if n==13
        assert(all(abs(A)>1e-5) && all(abs(B+A.*target)<1e-11))
    else
        assert(all(abs(B)>1e-5) && all(abs(A+B.*target)<1e-11))
    end
    % 即使在水平切点，也独立核对两个系数，而不只核对它们的比。
    step = 3e-6;
    ca = (F(x+step,y)-F(x-step,y))/(2*step);
    cb = (F(x,y+step)-F(x,y-step))/(2*step);
    assert(all(abs(ca-A)<1e-6) && all(abs(cb-B)<1e-6))
end
