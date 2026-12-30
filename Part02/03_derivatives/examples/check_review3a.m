function [blocks,outputs,logText] = check_review3a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '分别看括号的值和整式的斜率。末列由原函数两端的值算得。'
        '先沿一行比较两种算法，再沿一列比较两个输入的斜率。'
        '第一行和末行的波形都过零，斜率的符号相反。'
        '两点的方程残差都为零，斜率的系数为零时还要看最后一列。'
        '第一行标明有效位置。后两行逐对列出原下标和导数值。'
        '时间用秒计。中间两列是包络与相位的贡献，相加得到末列。'
        '中间一行两种公式都通过。上下两行的中心差商支持第二列。'
        '第一行的点偏离曲线。第二行用右端除以第三列才得到斜率。'
        '第一行原分式可算，末列多引入一个除零操作。'
        '首行两个负号抵消，末行内层斜率为零。末列由原式作差。'
        '两行的相位关于直角对称，电平相同而斜率相反。'
        '第二、三行都禁用。分别回查内层倒数和外层倒数的分母。'
        '先查原式残差。第四列为零而末列非零时，切线竖直。'
        '比较第一、三行的绝对值。相同的高度没有带来相同的斜率大小。'
        '在第一行，指数值虽然为零，指数的变化仍然影响斜率。'
        '注意原函数值的符号。前两行乘回负值后才能与末列一致。'
        '两列贡献一般不同。逐行相加的结果与整体函数的差商比较。'
        '负的内层值也允许。末行可检查约分时是否错误地改变了分母符号。'
        '先比较函数和导数的两列允许标记，再看两个内点的有限斜率。'
    };
    expected = {
        'x u d q -1 3 0 0.00000 0 1 -6 -6.00000 1 -1 0 -0.00000 2 3 54 54.00000'
        'x d b 1 0.50 0.50 4 3.25 3.25'
        'x y d 0.00 0.00000 6.28319 0.25 1.06250 0.50000 0.50 0.00000 -7.85398'
        'y F b c 0 0 0 -1.0000 1 0 0 -0.7183'
        'ok 0 0 1 1 0 0 pos 3 d 2.251803 pos 4 d -0.355798'
        't_s p q d_Vps 0.0 -0.500 -0.000 -0.500 0.5 -0.000 -2.447 -2.447 1.0 0.303 -0.000 0.303'
        'x d q b 0.5 -1.2092 -1.2092 -1.0328 1.0 -0.0000 0.0000 -0.0000 1.5 1.2092 1.2092 1.0328'
        'x F b d 1 -1 0 NaN 2 0 -3 0.33333'
        'u v d b -1 0.00 0.00 NaN 0 1.00 3.00 3.00 1 1.00 -1.50 -1.50'
        'u d q 2 8.37932 8.37932 1 0.00000 0.00000'
        'y d q 0.01832 0.12689 0.12689 0.01832 -0.12689 -0.12689'
        'x ok d -1.0 1 -0.1111 0.0 0 NaN 0.5 0 NaN 1.0 1 -1.0000'
        'x y F b c -1 0 0 0 -2 0 -1 0 1 1 1 0 0 2 2'
        'x d q 0.069 2.3391 2.3391 0.617 0.0000 0.0000 1.713 -0.4678 -0.4678'
        'x p r d -0.5 -0.2612 0.0000 -0.2612 0.0 0.0000 -0.0000 0.0000 0.5 -0.2612 -1.0926 -1.0426'
        'x y d q -1 -0.5000 1.2500 1.2500 0 -0.2500 -0.5000 -0.5000 2 1.5625 -2.9688 -2.9688'
        'p r sum q 1.000 0.540 1.540 1.540 0.000 0.471 0.471 0.471'
        'v p d 3.7321 -6.0000 -6.0000 0.2679 -6.0000 -6.0000 -1.0000 3.0000 3.0000'
        '-2 f=1 g=0 d= NaN -1 f=1 g=1 d= 0.26062 0 f=0 g=0 d= NaN 1 f=0 g=0 d= NaN 2 f=1 g=0 d= NaN 4 f=1 g=1 d= 0.71901'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'review3a.m'),notes,expected, ...
        '第二篇 第 3 章复习',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('REVIEW3A_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [F,a,b,c,d,f,g,h,ok,p,q,r] = deal([]);
    [s,t,u,v,x,y] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isequal(d,[0 -6 0 54]) && max(abs(d-q))<1e-6)
        case 2
            assert(isequal(d,[.5 3.25]) && isequal(d,b))
        case 3
            assert(max(abs(d-[2*pi .5 -5*pi/2]))<1e-13 && max(abs(y-[0 17/16 0]))<1e-14)
        case 4
            assert(all(F==0 & b==0 & c<0) && c(1)==-1)
        case 5
            assert(isequal(find(isfinite(d)),[3 4]) && all(isnan(d(~ok))))
            assert(max(abs(d(ok)-[-4/3+4/(5*log(1.25)), -2+2/(3*log(1.5))]))<1e-13)
        case 6
            assert(max(abs(p+q-[-.5 -pi*exp(-.25) .5*exp(-.5)]))<1e-14)
        case 7
            assert(max(abs(q-d))<1e-8 && b(2)==d(2) && all(abs(d([1 3])-b([1 3]))>.1))
        case 8
            assert(isequal(F,[-1 0]) && isnan(d(1)) && abs(3*d(2)-1)<1e-14)
        case 9
            assert(isequal(d,[0 3 -1.5]) && isnan(b(1)) && isequal(d(2:3),b(2:3)))
        case 10
            assert(abs(d(1)-4*sqrt(3)/sin(2)^2)<1e-13 && abs(d(2))<1e-14 && max(abs(q-d))<1e-7)
        case 11
            assert(max(abs(d-4*sqrt(3)*exp(-4)*[1 -1]))<1e-13 && max(abs(q-d))<1e-8)
        case 12
            assert(isequaln(d,[-1/9 NaN NaN -1]) && isequal(find(ok),[1 4]))
        case 13
            assert(all(F==0) && isequal(b,[0 1 2]) && isequal(c,[-2 1 2]))
        case 14
            assert(max(abs(q-d))<1e-7 && abs(d(1)+5*d(3))<1e-13 && abs(d(2))<1e-14)
        case 15
            assert(y(1)==1 && d(1)<0 && d(2)==0 && abs(d(3)-(cos(.5)^2*d(1)-sin(1)))<1e-13)
        case 16
            assert(max(abs(d-[1.25 -.5 -95/32]))<1e-13 && max(abs(q-d))<1e-7)
        case 17
            assert(max(abs(q-(p+r)))<1e-7 && abs(p(1)+r(1)-1-cos(1))<1e-14 && abs(p(2))<1e-14)
        case 18
            assert(max(abs(p-d))<1e-13 && max(abs(d-[-6 -6 3]))<1e-13 && v(3)<0)
        case 19
            assert(isequal(find(f),[1 2 5 6]) && isequal(find(g),[2 6]) && max(abs(d(g)-[2-log(4) 1+log(2)]/(2*sqrt(log(4)))))<1e-13)
    end
end
