function [blocks,outputs,logText] = check_review3c()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '复合导数要在内层输出所在的那一行查外层斜率。'
        '两项的内层输出相同，内层斜率却互为相反数。'
        '第一行两种程序同为零，第二行才暴露调用位置错误。'
        '第一行的导数为负，第二行没有定义，第三行才为正。'
        '先查原式能否取实值，再分辨哪些位置可以直接算斜率。'
        '首行按区间排列平均变化率，次行按位置排列瞬时变化率。'
        '两行都通过各自切点，另查首行的斜率和次行的截距。'
        '先核对两次速度，再用位置记录检查常数项。'
        '中行是解析求出的时刻，上下两行检验斜率的方向。'
        '两行分别在零秒和半秒取值，最后一行用位移核对半秒处的速度。'
        '前两行是原模型，后两行用同一对时刻检验平移后的模型。'
        '首行取整段平均值，末行取两厘米的平均值，二者对应的线段不同。'
        '斜率乘一件得到估计，实际增量按两次总成本之差计算。'
        '最后两笔记录夹住目标，整数采样时刻与连续到达时刻不同。'
        '第三行的 10 s 对应 2.5 个半衰期，末行用目标时刻回代。'
        '末行按题给的损失比例回查，时间要从同一起点计。'
        '先从外壳温度中减去环境值，再用目标温差核对到达时刻。'
        '用同一条棱长变化率在体积和表面积两个公式之间换算。'
        '液面半径随高度改变，回算流量时用当前截面。'
        '两项速度合成的大小和沿视线方向的分量不同。'
        '俯角在减小，光点却向右，末行用两个位置复查方向。'
    };
    expected = {
        'sum product quotient chain 1 -13 3.5 12'
        'x u h dh -2 -3 6 -20 2 -3 6 20'
        'x u dh bad 0 -1 -0 0 2 3 24 16'
        'x u dh 0.5 -0.75 -1.3333 1.0 0.00 NaN 2.0 3.00 1.3333'
        'x val use dh -2 1 1 -0.1875 -1 1 0 NaN 0 0 0 NaN 2 0 0 NaN 3 1 1 -0.7500'
        'avg 1.13565 -0.53635 inst 2.08060 -0.30729'
        'a m b err 0 -2.000 2.000 0 -1 -5.437 0.000 0'
        'a b c: -0.5 5 -4.5 v_mm_s: 4 -2 s_mm: 8'
        't_ms V V/ms 0.8242 3.7592 0.4287 0.9242 3.7798 0.0000 1.0242 3.7624 -0.3339'
        'mm mm/s mm/s^2 3.0000 -11.8923 -0.8577 -2.1429 -7.2335 16.3408 at 0.5 s: -7.2335 mm/s'
        'v_mm_s: 3.2000 3.8806 a_mm_s2: 1.1520 0.0761 v_mm_s: -3.2000 3.2000 a_mm_s2: 1.1520 1.1520'
        'avg: 7.000000 g/m local: 9.000000 g/m near: 8.999998 g/m'
        'estimate: 7.5000 yuan next: 7.5102 yuan gap: 0.0102 yuan'
        'N5: 1102.27 rate: 223.47/min time: 11.3577 min 11 min: 3720.16 12 min: 4556.25'
        's mV 0 1200.000 4 600.000 10 212.132 16 75.000'
        'k: 0.12771/h total: 18.03 h left: 14.03 h lost: 0.40 0.90'
        'min degC 0.00 74.00 8.00 48.00 16.00 35.00 21.60 30.00'
        'edge: 0.25 cm/min area: 18.00 cm^2/min volume: 27.00 cm^3/min'
        'radius: 2.00 cm rise: 0.7958 cm/s flow: 10.00 cm^3/s'
        'range rate: 4.4721 m/s relative: 5.0000 m/s estimate: 4.4721 m/s'
        'distance: 1.3856 m speed: 0.064000 m/s check: 0.064000 m/s'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'review3c.m'),notes,expected, ...
        '第二篇 第 3 章复习',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('REVIEW3C_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [B,C,M,N,T,a,avg,b,bad,c,d,dS] = deal([]);
    [dV,da,dg,dh,ds,err,extra,f,flow,g,h,ia] = deal([]);
    [ib,k,m,near,ok,p,q,r,rho,room,s,t] = deal([]);
    [t0,u,use,v,val,w,x,z] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isequal([ia ib k s p d c],[1 2 1 1 -13 3.5 12]))
        case 2
            assert(isequal(v,[6 6]) && isequal(d,4*x.^3-6*x))
        case 3
            assert(isequal(d,4*x.^3-4*x) && isequal(bad,[0 16]))
        case 4
            assert(isnan(d(2)) && max(abs(d([1 3])-[-4/3 4/3]))<1e-14)
        case 5
            assert(isequal(find(val),[1 2 5]) && isequaln(d,[-3/16 NaN NaN NaN -3/4]))
        case 6
            assert(max(abs([avg d]-[1.1356528840 -.5363548375 2.0806046117 -.3072872417]))<1e-9)
        case 7
            assert(m(1)==-2 && b(2)==0 && all(err==0) && abs(m(2)+5.43656365691809)<1e-13)
        case 8
            assert(isequal(p,[-.5 5 -4.5]) && isequal(v,[4 -2]) && s==8)
        case 9
            assert(d(1)>0 && d(3)<0 && abs(d(2))<1e-12 && abs(v(2)-6*4^(-1/3))<1e-12)
        case 10
            assert(abs(v(1)+1.5+6*sqrt(3))<1e-12 && abs(d-v(2))<1e-7 && max(abs(a+v+4.25*s))<1e-12)
        case 11
            assert(isequal(sign(v),[-1 1]) && max(abs(v.^2+x.*a-16))<1e-12)
        case 12
            assert(avg==7 && rho==9 && near<rho && near>8.99999)
        case 13
            assert(abs(m-7.5)<1e-14 && abs(extra-7.5102)<1e-10)
        case 14
            assert(abs(N(2)-600)<1e-10 && abs(N(t0)-4000)<1e-9 && m==12 && N(m-1)<4000 && N(m)>4000)
        case 15
            assert(abs(t0-16)<1e-12 && abs(v(3)-150*sqrt(2))<1e-11 && abs(v(4)-75)<1e-11)
        case 16
            assert(abs(k+log(.6)/4)<1e-14 && max(abs(1-r-[.4 .9]))<1e-13 && t>18 && t<18.1)
        case 17
            assert(max(abs(T-[74 48 35 30]))<1e-11 && abs(t0-8*log2(6.5))<1e-12)
        case 18
            assert(da==.25 && dS==18 && dS==4*dV/a)
        case 19
            assert(r==2 && abs(dh-2.5/pi)<1e-14)
        case 20
            assert(abs(ds-2*sqrt(5))<1e-13 && ds<5 && abs(ds-d)<1e-6)
        case 21
            assert(abs(v-.064)<1e-14 && abs(q-v)<1e-9 && z(2)>z(1))
    end
end
