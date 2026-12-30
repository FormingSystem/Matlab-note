function [blocks,outputs,logText] = check_hyp311c()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '第一列给等高点的横坐标。两点高度相同，左侧沿正向升高，右侧沿正向降低。'
        '百分数以深水近似值为分母。最后一列表示偏差是否不超过百分之一。'
        '两端斜率符号相反，和竖杆所成的锐角相同，末列的单位为度。'
        '两次支点等高且位置固定。第一行给原张力，下一行张力加倍，最低点升高。'
        '两种阻力下，最后一列给达到各自极限速度九成的秒数。第三列给一秒时的速度。'
        '首行对照初值和初始斜率。第二行把两种表达式放在同一时刻比较。'
        '第一行给切点，第二行给斜率和纵截距。计算截距时用的是未舍入的切点。'
        '第一行用双曲余弦，第二行用双曲正弦。末两列分别由指数式和合成式算出。'
    };
    expected = {
        'x_m y_m slope -3.8497 9.000 1.11803 3.8497 9.000 -1.11803'
        'v0 = 3.94933 m/s d_m m/s pct pass 1 2.9472 25.37 0 3 3.8593 2.28 0 5 3.9420 0.19 1'
        'x_m slope deg -6 -0.63665 57.517 6 0.63665 57.517'
        'top = 5.8547 m T_N a_m sag_m low_m 49 10.0 1.8547 4.0000 98 20.0 0.9068 4.9479'
        'k V_mps v1_mps t90_s 0.2 9.8995 7.4973 1.4872 0.8 4.9497 4.7645 0.7436'
        't y dy z 0.0 2.0000 -6.0000 2.0000 0.5 -0.4394 -4.5577 -0.4394'
        'x = 1.762747 y = 4.242641 s = 1.500000 b = 1.598520'
        'A beta y z -8 0.6931 -8.1497 -8.1497 8 0.6931 1.5548 1.5548'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'hyp311c.m'),notes,expected, ...
        '第二篇 第 3 章　3.11 双曲函数　应用练习',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('HYP311C_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [x,y,s,L,d,v,v0,pct,angle,low,top,a,sag,V,w,t90,v1,dy,t,b,z,A,p,q] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(max(abs(x-4*log((3+sqrt(5))/2)*[-1 1]))<1e-12)
            assert(all(abs(x)<5) && max(abs(y-9))<1e-13)
            assert(max(abs(s-[1 -1]*sqrt(5)/2))<1e-13)
        case 2
            e = exp(-4*pi*d/L);
            assert(max(abs((v/v0).^2-(1-e)./(1+e)))<1e-13)
            assert(isequal(pct<=1,logical([0 0 1])) && all(diff(v)>0))
        case 3
            assert(isequal(x,[-6 6]) && s(1)<0 && s(2)>0)
            assert(max(abs(angle-atand(1./abs(s))))<1e-12)
        case 4
            assert(max(abs(a-[10 20]))<1e-12 && low(2)>low(1))
            assert(max(abs(sag-2*a.*sinh(3./a).^2))<1e-13)
            assert(abs(low(1)-4)<1e-13 && all(abs(top-low-sag)<1e-13))
        case 5
            assert(max(abs(V.*w-9.8))<1e-13 && all(v1<V))
            assert(max(abs(tanh(w.*t90)-0.9))<1e-13 && t90(1)>1 && t90(2)<1)
        case 6
            assert(y(1)==2 && dy(1)==-6 && max(abs(y-z))<1e-13)
            assert(max(abs(dy+exp(2*t)+5*exp(-2*t)))<1e-13)
        case 7
            assert(abs(x-2*log(1+sqrt(2)))<1e-13 && abs(y-3*sqrt(2))<1e-13)
            assert(abs(s-1.5)<1e-13 && abs(1.5*x+b-y)<1e-13)
        case 8
            assert(max(abs(y-z))<1e-13)
            assert(max(abs(A.*exp(b)/2-p))<1e-13)
            assert(max(abs([1 -1].*A.*exp(-b)/2-q))<1e-13)
    end
end
