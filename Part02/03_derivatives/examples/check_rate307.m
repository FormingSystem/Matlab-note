function [blocks,outputs,logText] = check_rate307()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '先用右端减左端，再除以各自的秒数。最后一列每一行都属于一个区间。'
        '错配得到九个数。同向、等长的行向量或列向量都能逐段对应。末行的 0 表示时刻检查失败。'
        '固定 3 秒。从左侧得到略小的斜率，从右侧得到略大的斜率，两者都靠近 11 米每秒。'
        '按时刻读位置、速度和加速度。第 3 秒末速度为负，加速度为零。'
        '前后两段各向前走 20 米，中间退回 4 米。只看稀疏记录会低估路程。'
        'up 为 1 表示速率在增大。第 2 行的速度和加速度都是负数。'
        '从横坐标 1 米处向右取一段。缩短这段，平均线密度靠近每米 4 克。'
        '第 2 秒末和第 4 秒末的累计量相等，瞬时电流却方向相反。'
        '毫库仑除以毫秒得到安培。读成毫安时，数值还要乘 1000。'
        '先统一方向，再除以相应系数。末行是前两秒的平均反应速率。'
        '压强增大，体积减小。相对变化率取负号，得到正的压缩率。'
        '整数是模拟记录。平滑模型能给出每小时的变化率，不能还原每次跳变的时刻。'
        '中间两列分别是此刻每小时的增长率和随后一小时的增量。末列为相对增长率。'
        '第 3 列的长度单位不同。把流速也改为毫米每秒，梯度数值要乘 10。'
        '向管壁移动的距离越小，局部斜率给出的流速变化量越接近模型的差值。'
        '平均成本、边际成本和下一件的成本是三个不同的量。请对照第 2 行。'
        '批量增至原来的 10 倍，估计误差从 0.02 元增至 2 元。'
        '系数按标准化后的变量降幂排列。末行是五个拟合点的残差平方和。'
        '第 2 列对标准化坐标求导。第 3 列换回分钟，末列在原时间轴上独立取差商。'
        '先用五个读数拟合，再检验第 3 分钟的留出值。末行来自原始记录。'
        '输入越大，这个模型的灵敏度越小。最后一列比较输出与输入的相对变化。'
        '宽度增大和长度减小同时发生。第 1 秒末两项相消，前后两行却不相消。'
        '在候选值中，只有 0 和 6 的变化率为零。还要看附近的正负号。'
        '末列要求同一行的两个变化率都为零。只查其中一个会多选。'
        '每段平均电流的单位是毫安。最后一行按总电荷变化和总时长计算。'
        '只看标记为 1 的四行，两种电流给出相同记录。另两个时刻的净电荷不同。'
        '中间两列是电流和电阻各自变化带来的贡献。它们只在第 1 秒末相消。'
    };
    expected = {
        'from to dt ds v 0 1 1 1 1 1 3 2 14 7 3 6 3 51 17'
        'wrong size = 3 by 3 wrong (2,1) = 14 paired = 1 7 17 valid time = 0'
        'h left right 1.00 9.000 13.000 0.10 10.800 11.200 0.01 10.980 11.020 slope = 11'
        't s v a 0 0 24 -18 2 20 0 -6 3 18 -3 0 4 16 0 6 6 36 24 18'
        'changes = 20 -4 20 net = 36 m path = 44 m sparse = 36 m'
        't v a up 1.0 9.00 -12.0 0 2.5 -2.25 -3.0 1 3.5 -2.25 3.0 0 5.0 9.00 12.0 1'
        'dx mass mean 1.00 5.0000 5.000 0.20 0.8400 4.200 0.01 0.0401 4.010 local = 4 g/m from 0 = 3 g/m'
        't mC mA 0 0 6 2 8 2 3 9 0 4 8 -2 6 0 -6 2 to 4 s = 0 mA'
        'mC/ms A mA 0.200 0.200 200.0 -0.050 -0.050 -50.0'
        't dA dB dC r 0 -1.500 -0.500 1.000 0.500 2 -0.375 -0.125 0.250 0.125 3 -0.240 -0.080 0.160 0.080 mean r = 0.250'
        'p V dV beta 100 12.0 -0.120 0.0100 200 6.0 -0.030 0.0050 check = 1 1'
        'h count model rate 0 20 20.00 8.11 1 29 30.00 12.16 2 47 45.00 18.25 3 66 67.50 27.37 4 103 101.25 41.05 1 to 3 h = 18.50 per h'
        'h rate gain rel 0 8.109 10.000 0.4055 2 18.246 22.500 0.4055 4 41.053 50.625 0.4055'
        'r cm/s (cm/s)/mm 0 8.0 -0.0 1 6.0 -4.0 2 0.0 -8.0 in 1/s = -0 -40 -80'
        'dr exact local 0.50 -2.5000 -2.0000 0.10 -0.4200 -0.4000 0.01 -0.0402 -0.0400'
        'n avg mc next 20 7.40 3.80 3.82 50 5.60 5.00 5.02 100 5.80 7.00 7.02'
        'k exact est gap 1 5.02 5.00 0.02 5 25.50 25.00 0.50 10 52.00 50.00 2.00'
        'p = 2.5000 12.6491 32.0000 mu = 4.0000 3.1623 residual norm = 0.6325 SSE = 0.4000'
        't per z per min check 2 9.487 3.000 3.000 4 12.649 4.000 4.000 6 15.811 5.000 5.000'
        'estimate = 28.25 degC observed = 28.40 degC error = -0.15 degC mean = 2.8 3.3 4.3 5.8'
        'x y dy/dx rel 1 3.333 2.222 0.67 2 5.000 1.250 0.50 8 8.000 0.200 0.20'
        't area A B sum 0 16 8 -4 4 1 18 6 -6 0 2 16 4 -8 -4'
        'x rate zero 0 0.0 1 1 2.5 0 5 2.5 0 6 0.0 1 7 -3.5 0'
        'x y dx dy both 0 0 0 0 1 0 3 0 -6 0 2 0 6 0 0 2 3 0 0 1'
        'from to uC mA 0 2 6 3.00 2 5 -3 -1.00 5 9 8 2.00 overall = 1.2222 mA'
        'ms A B kept 0 0 0 1 2 6 6 1 3 5 7 0 5 3 3 1 6 5 2 0 9 11 11 1'
        't U a b dU/dt 0 8 -2 4 2 1 9 -3 3 0 2 8 -4 2 -2'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'rate307.m'),notes,expected, ...
        '第二篇第 3 章　3.7 自然科学和社会科学中的变化率',nargout~=1,here);
    if nargout ~= 1
        verifyCases(blocks)
        fprintf('RATE307_OK sections=%d\n',numel(blocks))
    end
end

function verifyCases(blocks)
    % 在解析断言时就标明这些名字是清单内的变量，避免解析成同名函数。
    [beta,second,first,model,next,eq,fit,area,test] = deal([]);
    % 从区间增量还原端点。故意让两个行列方向不一致，验证取错间隔。
    evalc(blocks(1).code);
    assert(isequal(s(1)+cumsum(v.*dt),s(2:end)) && isequal(v,[1 7 17]))
    evalc(blocks(2).code);
    assert(isequal(diag(bad),v) && bad(2,1)~=v(2) && any(diff(t)==0))
    evalc(blocks(3).code);
    assert(max(abs((left+right)/2-11))<1e-10 && all(left<11 & right>11))
    evalc(blocks(4).code);
    assert(isequal(t(v==0),[2 4]) && v(a==0)==-3)
    evalc(blocks(5).code);
    assert(sum(abs(ds))==44 && sum(abs(diff(few)))==36)
    evalc(blocks(6).code);
    assert(isequal(up,logical([0 1 0 1])))
    evalc(blocks(7).code);
    assert(max(abs(avg-4-dx))<1e-12)
    evalc(blocks(8).code);
    assert(avg==0 && I(2)==-I(4) && I(3)==0)
    evalc(blocks(9).code);
    assert(max(abs(I-direct))<1e-13 && max(abs(I*1e3-[200 -50]))<1e-12)
    evalc(blocks(10).code);
    assert(max(abs(dA/3+dC/2))<eps && isequal(-dB,r) && (C(2)-C(1))/4==0.25)
    evalc(blocks(11).code);
    assert(all(abs(V+p.*dV)<1e-12) && all(abs(p.*beta-1)<eps))
    evalc(blocks(12).code);
    assert(~isequal(n,model) && model(4)==67.5)
    evalc(blocks(13).code);
    assert(all(next>d) && max(abs(d./N-log(1.5)))<eps)
    evalc(blocks(14).code);
    assert(isequal(10*g,[0 -40 -80]) && isequal(v,[8 6 0]))
    evalc(blocks(15).code);
    assert(max(abs(d-est+2*h.^2))<1e-12)
    evalc(blocks(16).code);
    assert(max(abs(one-mc-0.02))<1e-12)
    evalc(blocks(17).code);
    assert(max(abs(exact-est-0.02*k.^2))<1e-12)
    evalc(blocks(18).code);
    assert(abs(S.normr^2-0.4)<1e-10 && max(abs(fit-20-2*t-0.25*t.^2))<1e-10)
    evalc(blocks(19).code);
    assert(max(abs(dt-q))<1e-9 && max(abs(dt-2-x/2))<1e-10 && all(abs(dz-q)>1))
    evalc(blocks(20).code);
    assert(~ismember(3,t) && abs(f(3)-test+0.15)<1e-12)
    evalc(blocks(21).code);
    assert(max(abs(rel-2./(x+2)))<eps)
    evalc(blocks(22).code);
    assert(isequal(first+second,4-4*t) && area(1)==area(3) && area(2)>area(1))
    evalc(blocks(23).code);
    assert(isequal(x(d==0),[0 6]) && d(end)<0)
    evalc(blocks(24).code);
    assert(isequal(find(eq),[1 4]) && any((dx==0)~=(dy==0)))
    evalc(blocks(25).code);
    assert(isequal(I,[3 -1 2]) && abs(mean(I)-sum(dQ)/sum(dt))>0.1)
    evalc(blocks(26).code);
    assert(isequal(qa(keep),Q) && isequal(qb(keep),Q) && all(qa(~keep)~=qb(~keep)))
    evalc(blocks(27).code);
    assert(isequal(a+b,2-2*t) && isequal(U,9-(t-1).^2))
end
