function [blocks,outputs,logText] = check_hyp311()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '横向读一行。前两列是两个指数，分别求半差与半和，再把第三列除以第四列。'
        '中行输入为零。第一、三列发生零除，只有中间的双曲正割在这里有实数值。'
        '两个指数先舍入成相同的数，相减后得零。直接调用仍保留了小输入。'
        '末列比较的是存储值与一。最后一行用两个无穷大相除，直接调用仍给出有限值。'
        '首列是水平位置。两端等高，中点最低，末行是支点与最低点的高度差。'
        '前两列为水深和无量纲比值。速度比显示为一时，须分清显示精度和深水极限。'
        '末行的平方差丢掉了单位量。右两列数学上相等，直接平方仍保留小正数。'
        '三行是三对输入。末行把第二组转为列后，三个和变成九个和。'
        '同一位置分别用链式法则和中心差商求斜率。末行用未舍入的数检查两点。'
        '末行的第一种算法先减去一，结果变成零。右列先用半角公式消去这一步。'
        '首列为原输入。第三列失去了负号，末列保留原来的符号。'
        '只反查第二至第四笔。未通过严格范围检查的位置保留缺失标记，原顺序不变。'
        '第二行中平方再加一，加上的一先丢失，开方后两项恰好抵消。末行用正输入和奇性核对有限的负结果。'
        '右两列逐项相等。把输入取倒数和把结果取倒数，得到的是不同的数。'
        '两处差商都为负。若根式外漏掉绝对值，负输入这一行会算出相反的符号。'
        '第二行没有命中基点，但正弦已舍入成一。末列只在内层结果通过时填写。'
        '两轮分别回代后打印。前三行校正前，后三行校正后。依次为电压、左右支位移、重合标志。'
        '依次列输入、旧值、新值、各自异常标志。末行是同一点的两种斜率。'
    };
    expected = {
        'p q s c r 0.5 2.0 -0.75 1.25 -0.6 1.0 1.0 0.00 1.00 0.0 2.0 0.5 0.75 1.25 0.6'
        'csch sech coth -1.333 0.800 -1.667 Inf 1.000 Inf 1.333 0.800 1.667'
        'p == q: 1 half diff: 0 sinh: 1e-18'
        'x ratio tanh eq1 0 0.000000 0.000000 0 2 0.964028 0.964028 0 20 1.000000 1.000000 1 800 NaN 1.000000 1'
        'x_m u y_m -6 -0.6 5.8547 0 0.0 4.0000 6 0.6 5.8547 sag_m: 1.8547'
        'd_m u v_mps v/v0 0.3 0.157 1.7085 0.3947 3.0 1.571 4.1453 0.9577 30.0 15.708 4.3285 1.0000 v0_mps: 4.3285'
        'x diff 1-t^2 sech^2 0 1.00 1 1 1 1.00 0.42 0.42 20 0.00 0 1.7e-17'
        'x+y a b ok 0 -1.8134 1.8134 1 2 0.0000 3.6269 1 1 5.5965 -4.4213 1 size: 3 by 3'
        'x u d q 0.5 1 1.17520 1.17520 2.0 2 1.81343 1.81343 near: 1'
        'h q r 1e-02 1.0016678 1.0016678 1e-06 1.0000002 1.0000002 1e-20 0.0000000 1.0000000'
        'x cosh backC backS -2 3.7622 2.000 -2.000 0 1.0000 0.000 0.000 2 3.7622 2.000 2.000'
        'v ok u -1.0 0 NaN -0.5 1 -0.54931 0.0 1 0.00000 0.5 1 0.54931 1.0 0 NaN 1.1 0 NaN'
        'w log asinh 0.4142 -0.8814 -0.8814 0 -Inf -23.7190 odd: -23.7190'
        'x acsch asinh(1/x) -2.0 -0.481212 -0.481212 0.5 1.443635 1.443635 2.0 0.481212 0.481212 1/asinh(2): 0.692696'
        'x formula slope -2 -0.2236068 -0.2236068 2 -0.2236068 -0.2236068'
        'x-a hit ok slope -1.0e-01 0 1 10.0670 -1.0e-09 0 0 NaN 0.0e+00 1 0 NaN 1.0e-01 0 1 -10.0670'
        '1.98 NaN NaN 0 2.00 0.0000 0.0000 1 2.50 -3.4657 3.4657 0 2.00 0.0000 0.0000 1 2.02 -0.7065 0.7065 0 2.52 -3.5317 3.5317 0'
        'u old new badP badQ -800 NaN -5 1 0 -20 -5 -5 0 0 0 0 0 0 0 20 5 5 0 0 800 NaN 5 1 0 d: 0 8.5e-17'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'hyp311.m'),notes,expected, ...
        '第二篇 3.11　双曲函数',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('HYP311_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [x,p,q,s,c,r,a,b,d,y,u,v,v0,e,h,f,ok,w,l,U,back,err] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(max(abs([s;c;r]-[-.75 0 .75;1.25 1 1.25;-.6 0 .6]),[],'all')<1e-14)
        case 2
            assert(isinf(a(2)) && isinf(d(2)) && b(2)==1)
            assert(max(abs([a(1)+4/3 b(1)-.8 d(3)-5/3]))<1e-14)
        case 3
            assert(p==q && x~=0 && sinh(x)==x)
        case 4
            assert(isnan(a(end)) && all(isfinite(b)) && all(b(3:4)==1))
        case 5
            assert(y(1)==y(3) && y(2)==4 && abs(y(1)-(5*exp(.6)+5*exp(-.6)-6))<1e-13)
        case 6
            assert(all(diff(v)>0) && all(v<v0))
            assert(max(abs((v/v0).^2-(1-exp(-2*u))./(1+exp(-2*u))))<1e-14)
        case 7
            assert(a(3)==0 && b(3)==0 && abs(c(3)/(4*exp(-40))-1)<1e-12)
        case 8
            assert(all(e<1e-12) && isequal(x+y,[0 2 1]) && isequal(size(x+y.'),[3 3]))
        case 9
            assert(all(abs(q-d)<1e-8) && all(abs(q-2*d)>1))
        case 10
            assert(q(end)==0 && abs(r(end)-1)<1e-14 && abs(q(1)-r(1))<1e-12)
        case 11
            assert(max(abs(p-abs(x)))<1e-14 && max(abs(q-x))<1e-14)
        case 12
            assert(isequal(find(ok),2:4) && all(isnan(u(~ok))))
            assert(max(abs(tanh(u(ok))-v(ok)))<1e-14)
        case 13
            assert(x(2)^2+1==x(2)^2 && a(2)==-x(2))
            assert(w(2)==0 && b(2)==-Inf && abs(c(2)+log(2e10))<1e-13)
        case 14
            assert(max(abs(a-b))<1e-14 && abs(a(3)-1/asinh(2))>.2)
        case 15
            assert(all(q<0) && max(abs(q-d))<1e-8 && abs(d(1)+1/sqrt(20))<1e-14)
        case 16
            assert(x(2)<a && v(2)==1 && all(isnan(d(2:3))))
            assert(d(1)>10 && d(4)<-10 && abs(d(1)+d(4))<1e-12)
        case 17
            assert(all(abs(2*cosh(l/5)-U)<1e-13) && isequal(l,-r) && nnz(U==2)==1)
            assert(abs(r(3)-5*log(1.26+sqrt(1.26^2-1)))<1e-13)
        case 18
            assert(isequal(find(isnan(p)),[1 5]) && isequal(q,[-5 -5 0 5 5]))
            assert(1-tanh(20)^2==0 && abs(5*sech(20)^2/(20*exp(-40))-1)<1e-12)
    end
end
