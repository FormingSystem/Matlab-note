function [blocks,outputs,logText] = check_loginv306a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        'L01 检查常用对数。它在 1 处的斜率小于自然对数的斜率 1。L02 在 2 处检查复合函数。'
        'L03 负输入也能使真数为正。L04 乘积求导产生的常数项与后一项的导数相消。'
        '角度按弧度输入。L06 中 2x 的余弦为负，平方后仍能取实对数。'
        'L07 的真数等于 1，导数却不等于零。L08 的分母含对数的平方，斜率为负。'
        'L09 在负半轴上核对。L10 取根式内部为正的点，中心差商的两次取样均合法。'
        'L11 的导数由两项相加得到。L12 的系数 1/2 与平方项求导产生的 2 抵消。'
        'L13 在左侧区间取样。L14 用常用对数，求导时分母里仍有 ln(10)。'
        'L15 除以的是内层对数。L16 原分母的导数为负，商法则的分子中出现加号。'
        'L17 同时用到两个对数常数。L18 分子分母均为负，实立方根保留负号，商为正。'
        'L19 绝对值内为负，商中仍须保留负分母。L20 中心差商直接使用原三角式。'
        'L21 先化简再求导，差商使用未化简的式子。L22 指数为零，指数的导数并不为零。'
        'L23 只在正半轴上化简和核验。L24 要使比值严格为正，两个端点都不能取。'
        '两行都在 2 处验算。L25 有一个常数项。L26 内层换底因子约去，外层的 ln(3) 仍保留。'
        'L27 的真数在负半轴仍为正。L28 在正切为负处验证，不能直接对正切取实对数。'
        'd1 和 d2 分别是一阶、二阶导数。最后一列用原函数三个值核对 d2，分母为步长的平方。'
        'L31 在正割为负处验算，一阶导数为负，二阶导数为正。L32 的二阶导数在检查点为负。'
        '两行只验定义域内部的点。L33 另需排除分母零点。L34 左端能算函数值却没有有限右导数。'
        'L35 在左侧区间验算。L36 输入为 2，三层对数都能计算，最外层的结果可以为负。'
        'L37 先查外层真数。L38 平方后负输入也能取对数，斜率的负号来自 2/x。'
        '两处函数值都为零，切点位置不同。先按行确定横坐标，再把该行斜率写进点斜式。'
        'L41 在 2 处下降。L42 在根号 e 处有水平切线。末位显示为零本身不足以判定水平。'
        '首列是求出的参数。L43 给出直线项系数，L44 给出对数底数。后两列应分别回到目标斜率。'
    };
    expected = {
        'x slope check L01 1.000 0.43429 0.43429 L02 2.000 0.50000 0.50000'
        'x slope check L03 -1.000 0.66667 0.66667 L04 2.000 1.38629 1.38629'
        'x slope check L05 2.000 0.18346 0.18346 L06 1.047 6.92820 6.92820'
        'x slope check L07 -2.000 1.00000 1.00000 L08 0.500 -8.32548 -8.32548'
        'x slope check L09 -1.000 -5.00000 -5.00000 L10 0.250 1.57441 1.57441'
        'x slope check L11 2.000 -0.60273 -0.60273 L12 -1.000 -0.75000 -0.75000'
        'x slope check L13 -3.000 -0.96180 -0.96180 L14 0.393 0.86859 0.86859'
        'x slope check L15 1.000 1.44270 1.44270 L16 1.500 2.95519 2.95519'
        'x slope check L17 2.000 16.37964 16.37964 L18 -1.000 -3.80000 -3.80000'
        'x slope check L19 2.000 2.00000 2.00000 L20 0.393 2.82843 2.82843'
        'x slope check L21 2.000 -0.20000 -0.20000 L22 0.500 0.50000 0.50000'
        'x slope check L23 0.500 3.29744 3.29744 L24 0.200 4.68750 4.68750'
        'x slope check L25 2.000 0.11371 0.11371 L26 2.000 1.11172 1.11172'
        'x slope check L27 -1.000 0.44721 0.44721 L28 -0.785 -2.00000 -2.00000'
        'd1 d2 check2 L29 1.1972 -0.1225 -0.1225 L30 0.5000 -1.0000 -1.0000'
        'd1 d2 check2 L31 -3.4641 16.0000 16.0000 L32 0.3333 -0.4444 -0.4444'
        'x slope check L33 3.000 4.00000 4.00000 L34 1.000 0.28868 0.28868'
        'x slope check L35 -1.000 -1.20000 -1.20000 L36 2.000 1.10421 1.10421'
        'x slope check L37 1.000 1.50000 1.50000 L38 -0.500 -4.00000 -4.00000'
        'x slope check L39 4.000 4.00000 4.00000 L40 1.000 1.00000 1.00000'
        'x slope check L41 2.000 -0.40930 -0.40930 L42 1.649 0.00000 0.00000'
        'param slope check L43 7.0000 5.00000 5.00000 L44 0.1353 -2.00000 -2.00000'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'loginv306a.m'),notes,expected, ...
        '第二篇 3.6　对数函数与反三角函数的导数　L01～L44',nargout~=1,here);
    if nargout ~= 1
        verifyRules(blocks)
        fprintf('LOGINV306A_OK sections=%d\n',numel(blocks))
    end
end

function verifyRules(blocks)
    l = log(2);
    theory = [1/log(10) 1/2 2/3 2*l cos(2*l) 4*sqrt(3) 1 -4/l^2 ...
        -5 2/sqrt(3-2*l) (1.5*cos(2)-l*sin(2))*l^2 -3/4 ...
        -2/(3*l) 2/log(10) 1/l 4/3+4*log(1.5) ...
        9*(log(3)+1/(2*l)) -19/5 2 2*sqrt(2) ...
        -1/5 1/2 2*exp(0.5) 75/16 1.5-2*l (1+1/l)/(2*log(3)) ...
        1/sqrt(5) -2 (l+1)/sqrt(2) 1/2 -2*sqrt(3) 1/3 ...
        4 1/sqrt(12) -6/5 1/(4*l*log(2*l)) 1.5 -4 ...
        4 1 0.5-sin(2) 0 5 -2];
    second = [-l/(4*sqrt(2)) -1;16 -4/9];
    for i = 1:numel(blocks)
        verifyPair(blocks(i).code,i,theory(2*i-1:2*i),second)
    end
    % 负输入允许在平方内或实立方根内，不能拆成分别对负数取实对数。
    assert(~isreal(log(-2)) && log((-2)^2)==log(4))
    assert(isreal(nthroot(-5,3)) && ~isreal((-5)^(1/3)))
    % L28 在负支上应取绝对值。L34 在左端点函数存在，导数公式分母为零。
    x = -pi/4;
    assert(abs(sqrt((1-cos(2*x))/(1+cos(2*x)))-abs(tan(x)))<1e-12 && tan(x)<0)
    x = exp(-3);
    assert(abs(log(x)+3)<1e-15 && 3+log(x*0.99)<0 && 3+log(x*1.01)>0)
end

function verifyPair(code,n,target,second)
    evalc(code);
    assert(isequal(size(p),[1 2],size(q)) && isreal(p) && isreal(q))
    assert(all(abs(p-target)<1e-12),'清单 %d 的斜率与解析值不符。',n)
    t = 3e-6;
    trial = [f(a+t)-f(a-t) g(b+t)-g(b-t)]/(2*t);
    assert(isreal(trial) && all(abs(trial-target)<1e-7))
    if n==15 || n==16
        assert(all(abs(r-second(n-14,:))<1e-12))
        assert(all(abs(q-r)<1e-5))
    else
        assert(all(abs(q-p)<1e-7))
    end
    if n==20
        assert(f(a)==0 && g(b)==0)
    elseif n==21
        assert(g(1)==0 && abs(g(b)-exp(-1)/2)<1e-12)
    elseif n==22
        assert(abs(c-7)<1e-12 && abs(d-exp(-2))<1e-12)
    end
end
