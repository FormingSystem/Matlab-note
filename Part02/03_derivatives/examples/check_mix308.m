function [blocks,outputs,logText] = check_mix308()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '两行的混合液流量相同。成分占比从 45% 降到 30%，末列的成分流出速率也随之降低。'
        '首列为起始小时。后两列比较按起点速度估算的一分钟损失和模型给出的损失，单位为毫升。'
        '两种算法都得到约 1.365 升。末行除以 5 升得到体积分数，不能当作剩余升数。'
        '第 2 小时末，先快后慢的方案已排出 2 升，余量较少。第 4 小时末的两份余量相等。'
        '每批先排后补。批数增加时，末列中连续模型与分批模型的余量差逐渐减小。'
        '前四行按先取后补计算。后两行误把预留当连续置换，代回原条件后比例低于下限。'
        '第二行只有零可行。第三行连零都不满足，最大值记为 NaN。'
        '两行比例印到三位小数都为 0.250。核对未舍入的值，只有第一行达到下限。'
        '前两行数据的三项之和均为 2.25 升。漏记预留成分会把第二种损失高估为 1 升。'
        '分段数增至十倍。按速率曲线算出的排出量逐渐稳定，末列的守恒残差约缩小为原来的百分之一。'
        '先看两列累计排量，再看相应余量。第 1 小时末 A 的累计排量更小，余量更多。'
        '第二行允许预留零升。末行没有可行值，预留量和回代比例均留作 NaN。'
        '前两行每列是一种方案，每行是一批。下表每行是一种方案，三处的染料体积应合计 5 升。'
    };
    expected = {
        'R_L frac q_L/h out_L/h 2.25 0.450 0.625 0.28125 1.50 0.300 0.625 0.18750'
        'h rate_L/h est_mL loss_mL 0 0.28125 4.6875 4.6826 1 0.24820 4.1367 4.1324 2 0.21904 3.6506 3.6468'
        'R0 = 2.250 L k = -0.125 /h end = 1.36469398 L direct = 1.36469398 L fraction = 0.27293880'
        'h S_L fast_L even_L 0 0.00 2.25000 2.25000 2 2.00 1.50822 1.75230 4 2.50 1.36469 1.36469'
        'n end_L gap_L 1 1.125000 0.239694 2 1.265625 0.099069 10 1.347158 0.017536 100 1.362983 0.001711 continuous = 1.364694 L'
        'base = 0.272938797 x = 0.420218692 L start = 0.412180318 end = 0.250000000 other x = 0.438933325 L other end = 0.248978410'
        'limit ok max_L 0.25000000 1 0.420219 0.27293880 1 0.000000 0.28000000 0 NaN'
        'x_L short h_8dp ok 0.420 0.250 0.25001194 1 0.421 0.250 0.24995735 0'
        'case held left lost 1 0.00000 1.36469 0.88531 2 0.18910 1.25000 0.81090 less = 0.07440443 L omitting held = 1.00000 L'
        'n out_L error_L 10 0.81107052 +1.689e-04 100 0.81090328 +1.689e-06 1000 0.81090161 +1.689e-08'
        'h SA SB RA_L RB_L 0 0.0 0.0 5.0000 5.0000 1 0.5 1.0 4.7561 4.5242 2 2.0 2.0 4.0937 4.0937'
        'limit ok max_L check 0.35000 1 1.45018 0.35000 0.40937 1 0.00000 0.40937 0.42000 0 NaN NaN'
        'batch 1: 0.500 0.400 L batch 2: 0.450 0.360 L x held left lost err 0 0.0 4.05 0.950 +0.0e+00 2 1.0 3.24 0.760 +0.0e+00'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'mix308.m'),notes,expected, ...
        '第二篇第 3 章　应用专题　手术中控制红细胞流失',nargout~=1,here);
    if nargout ~= 1
        verifyCases(blocks)
        fprintf('MIX308_OK sections=%d\n',numel(blocks))
    end
end

function verifyCases(blocks)
    % 单独保留未舍入的中间量，分清速率、整段损失及两种体积。
    [start,rate,initial,even,base,last,low,cap,batch,flow,spanH,left,out,err,loss,back] = deal([]);
    evalc(blocks(1).code);
    assert(max(abs(out-[0.28125 0.1875]))<eps && isequal(a(3,:),[0.625 0.625]))
    evalc(strrep(blocks(1).code,'q = 0.625;','q = 0;'));
    assert(isequal(out,[0 0]) && all(-q*R/V==0))
    evalc(strrep(blocks(1).code,'[2.25 1.50]','[0 1.50]'));
    assert(q>0 && out(1)==0 && out(2)>0 && -q*R(1)/V==0)
    evalc(blocks(2).code);
    endR = 2.25*exp(-(start+dt)/8);
    assert(all(rate*dt>loss) && max(abs(R-endR-loss))<1e-14 && all(diff(loss)<0))
    evalc(blocks(3).code);
    assert(abs(last-2.25/sqrt(exp(1)))<1e-14 && k*spanH==-0.5)
    evalc(blocks(4).code);
    assert(isequal(S,[0 2 2.5]) && R(2)<even(2) && R(end)==even(end))
    % 故意换成不等时距和另一组流速，检查每段的配对。
    changed = strrep(blocks(4).code,'[0 2 4]','[0 1 4]');
    evalc(strrep(changed,'[1 0.25]','[1 0.5]'));
    assert(isequal(S,[0 1 2.5]) && R(2)~=even(2) && R(end)==even(end))
    evalc(blocks(5).code);
    assert(batch(1)==1.125 && batch(2)==1.265625 && all(diff(batch)>0) && all(batch<flow))
    evalc(blocks(6).code);
    assert(x>0.420 && x<0.421 && wrong>x && base*(1-wrong/V)<low)
    assert(abs(R*exp(-S/V)-1.25)<1e-14 && abs(x-(5-1.25*exp(0.5)/0.45))<1e-14)
    assert((low>0) && (low<=base))
    assert(~(0<low<=base))  % 故意连写，先比较得到真，再用 1 与 base 比较。
    evalc(blocks(7).code);
    assert(isequal((low>0) & (low<=base),ok))
    assert(isequal(ok,[true true false]) && cap(1)==x && cap(2)==0 && isnan(cap(3)))
    evalc(blocks(8).code);
    assert(all(round(h,3)==0.25) && h(1)>0.25 && h(2)<0.25 && isequal(ok,[true false]))
    evalc(blocks(9).code);
    assert(max(abs(saved+inside+lost-2.25))<1e-14)
    assert(abs(inside(2)-1.25)<1e-14 && abs(lost(1)-lost(2)-0.074404427)<1e-9)
    evalc(blocks(10).code);
    assert(err>0 && err<2e-8 && abs(out-lost(2)-err)<1e-14)
    assert(abs(held-0.45*x)<eps && x+last+out-2.25>0.23)
    evalc(blocks(11).code);
    assert(isequal(S,[0 0.5 2;0 1 2]) && R(1,2)>R(2,2) && R(1,3)==R(2,3))
    evalc(blocks(12).code);
    assert(x(1)>1.45 && x(1)<1.451 && x(2)==0 && isnan(x(3)) && isnan(back(3)))
    assert(isequal(ok,[true true false]) && max(abs(back(ok)-low(ok)))<1e-14)
    evalc(blocks(13).code);
    assert(max(abs(left-[5 4]*0.9^2))<1e-14 && max(abs(lost-[0.95 0.76]))<1e-14)
    assert(max(abs(err))<1e-14 && abs(diff(held+left)-0.19)<1e-14)
end
