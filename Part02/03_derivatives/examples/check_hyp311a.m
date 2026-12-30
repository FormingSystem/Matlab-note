function [blocks,outputs,logText] = check_hyp311a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '中间一行是零点。首末两行只有双曲余弦不变。输入列显示三位小数，计算使用原值。'
        '在零处不对双曲正弦取倒数。末两行把输入换成一，对照双曲余弦的倒数与反函数。'
        '前两列用同一个输入算第一组，后两列算第二组。零点看不出双曲正弦系数的符号。'
        '负输入处跳过两个对数表达式。末列单算有理式，首行有数也不能拿来补原式。'
        '末行比较差值与直接算出的负指数。两项在相减之前已舍入成同一个数。'
        '末两列只有符号不同。零点两式都得一，第二行就能判别应取哪一列。'
        '第一行的缺失标记来自主动跳过零点。末行商式里的标记来自零除以零。'
        '末行的后两列在实数运算中相等。先取双曲余弦再减一，小量已经丢失。'
        '第一列是对数的真数。末两列分别对应真数的负二次幂和负二分之一次幂。'
        '第一行由负的双曲正切反查。后两行的双曲余弦相同，双曲正弦的符号相反。'
        '上表由零的左侧换到右侧。下表同一比值用两种写法，先约去增长因子可以避开溢出。'
        '从上到下依次为双曲余弦、正切、余割、正割、余切。左列用公式，右列用中心差商。'
        '三列分别经过双曲正弦、余弦、正切再反查。第一行注意正负号，末行留意无穷大。'
        '左起第二列是中心差商。只测正输入，两种公式都像是对的。负输入能揭示漏掉的绝对值。'
    };
    expected = {
        'x sh ch th -1.099 -1.3333 1.6667 -0.8000 0.000 0.0000 1.0000 0.0000 1.099 1.3333 1.6667 0.8000'
        'x sh csch asinh -3 -10.018 -0.100 -1.818 0 0.000 NaN 0.000 3 10.018 0.100 1.818 sech(1) = 0.648 acosh(1) = 0.000'
        'f g p q -2.00 -2.00 12.25 12.25 2.00 2.00 4.00 4.00 7.00 7.00 4.75 4.75'
        'x sh ch ratio -2.0 NaN NaN 2.125 0.5 -0.750 2.125 2.125 2.0 0.750 2.125 2.125'
        'x sum diff ref -1 0.37 2.7 2.7 0 1 1 1 1 2.7 0.37 0.37 20 4.9e+08 0 2.1e-09'
        'x y s-t p-q p+q 0 0 0.000 1.000 1.000 1 1 0.000 1.000 3.762 -1 1 -3.627 3.762 1.000'
        'x diff ratio direct 0 NaN 0.000 0.000 1 1.000 -0.762 -0.762 20 1.000 NaN -0.762'
        'x sh2 diff square 1 3.6 2.8 2.8 1e-09 2e-09 0 2e-18'
        'u th r power 0.25 -0.8824 16.0000 2.0000 1 0.0000 1.0000 1.0000 4 0.8824 0.0625 0.5000'
        'sh ch csch sech coth -1.33 1.67 -0.75 0.60 -1.25 2.40 2.60 0.42 0.38 1.08 -2.40 2.60 -0.42 0.38 -1.08'
        'x coth csch -0.01 -100.003 -99.998 0.01 100.003 99.998 u ratio scaled 3 0.498761 0.498761 800 NaN 0.500000'
        'formula central -1.175201 -1.175201 0.419974 0.419974 -1.117286 -1.117286 0.493554 0.493554 -0.724062 -0.724062'
        'x backS backC backT -2 -2.00 2.00 -2.00 0 0.00 0.00 0.00 2 2.00 2.00 2.00 20 20.00 20.00 Inf'
        'x diff no_abs abs -2.0 -0.224 0.224 -0.224 -0.5 -1.789 1.789 -1.789 0.5 -1.789 -1.789 -1.789 2.0 -0.224 -0.224 -0.224'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'hyp311a.m'),notes,expected, ...
        '第二篇 第 3 章　3.11 双曲函数　H01～H34',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('HYP311A_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [x,y,z,u,a,b,c,f,g,p,q,d,s,t,v,r,k] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(max(abs(sinh(x)-[-4 0 4]/3))<1e-14)
            assert(max(abs(cosh(x)-[5 3 5]/3))<1e-14)
        case 2
            assert(isequal(isnan(r),x==0) && all(abs(r(k).*sinh(x(k))-1)<1e-14))
            assert(max(abs(sinh(asinh(x))-x))<1e-14)
        case 3
            assert(max(abs(f-g))<1e-14 && max(abs(p-q))<1e-14)
            assert(max(abs(q-[12.25 4 4.75]))<1e-14)
        case 4
            assert(isfinite(q(1)) && isnan(y(1)) && isnan(z(1)))
            assert(all(abs(z(k)-q(k))<1e-14))
            assert(max(abs(y(k)-(x(k)-1./x(k))/2))<1e-14)
        case 5
            assert(c(end)==s(end) && exp(-x(end))>0)
            assert(max(abs((c+s)./exp(x)-1))<1e-14)
        case 6
            assert(max(abs(s-t-sinh(x-y)))<1e-14)
            assert(max(abs(p-q-cosh(x-y)))<1e-14 && p(2)+q(2)>3)
        case 7
            assert(isnan(a(1)) && all(abs(a(k)-1)<1e-14))
            assert(isnan(b(3)) && t(3)==1 && u(3)==1)
            assert(abs(tanh(x(3)-y(3))-b(2))<1e-14)
        case 8
            assert(max(abs(y-sinh(2*x)))<1e-14)
            assert(p(2)==0 && abs(q(2)/2e-18-1)<1e-14)
        case 9
            assert(max(abs(r-u.^(-2)))<1e-13)
            assert(max(abs(z-1./sqrt(u)))<1e-14)
        case 10
            assert(max(abs(x-[-log(3) log(5) -log(5)]))<1e-14)
        case 11
            assert(all(sign(x)==sign(coth(x))) && isnan(r(end)))
            assert(abs(r(1)-q(1))<1e-14 && q(end)==0.5)
        case 12
            assert(max(abs(d-q))<1e-9 && all(sign(d)==[-1;1;-1;1;-1]))
        case 13
            assert(max(abs(a-x))<1e-14 && max(abs(b-abs(x)))<1e-14)
            assert(max(abs(c(1:3)-x(1:3)))<1e-14 && c(end)==Inf)
        case 14
            assert(max(abs(q-d))<1e-9 && all(d<0) && all(p(x<0)>0))
    end
end
