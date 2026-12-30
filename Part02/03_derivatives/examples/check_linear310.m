function [blocks,outputs,logText] = check_linear310()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '同一个初速度用于两次预测。末列是预测半径减去恒流模型半径，单位为厘米。'
        '第一列是输入 x。第二列是根号内的数，后两列是切线估值和直接开方的结果。'
        '误差取切线值减函数值。第三列用科学记数显示小量，第四列用代换后的平方式复查。'
        '同在新基点求值。旧切线仍取原来的系数，重建的切线才通过新切点。'
        '每行是一种竖直误差限和两个横坐标。求根返回的两个位置不属于严格合格区间。'
        '前四行只看整点。后两列分别按严格小于和允许等号判断，边界处结果不同。'
        '同一个摆角先换算为弧度。第三行直接把度数送给正弦函数，连方向都可能错。'
        '横向误差取弧度近似减正弦投影，轴向误差取全长减余弦投影。两列单位都是毫米。'
        '第二列是原曲线上的变化量，第三列是切线上的变化量。末列取微分减实际增量。'
        '第一行记录计算机实际形成的横坐标差。后两行分别用这个点求增量和用原步长求微分。'
        '第一行只有变化量。加回基点函数值，才得到与前面切线法相同的近似值。'
        '前两列同号。第三列是按两端半径计算的实际增量，最后一行给出相对于名义体积的百分比估计。'
        '两侧输出都比名义值大。斜率为零只能消去一次项，不能保证测量误差没有影响。'
        '对照端点的绝对偏差与微分幅值。正端略超出估计量，不能把估计量当作上界。'
        '首列给出两次求根的结果。中间一列是代数解，末列将数值根代回误差方程。'
    };
    expected = {
        's L_cm r_cm err_cm 0.1 10.0200 10.019960 +0.000040 1.0 10.2000 10.196128 +0.003872'
        'x u L f 3.7 8.7 2.950000 2.949576 4.6 9.6 3.100000 3.098387'
        'x f err check -5.0 0.000 1.50e+00 1.50e+00 0.0 2.236 9.73e-02 9.73e-02 3.7 2.950 4.24e-04 4.24e-04 4.0 3.000 0.00e+00 0.00e+00 4.6 3.098 1.61e-03 1.61e-03 11.0 4.000 1.67e-01 1.67e-01'
        'old = 4.166667 new = 4.000000 ref = 4.000000'
        'tol lo hi 0.37500 -2.75000 15.25000 0.09375 0.06250 9.06250'
        'x err < <= 0.0000 0.097265 0 0 1.0000 0.050510 1 1 9.0000 0.091676 1 1 10.0000 0.127017 0 0 0.0625 0.093750 0 1 9.0625 0.093750 0 1'
        'rad +0.0872665 sin(rad) +0.0871557 sin(raw) -0.9589243 sind +0.0871557'
        'deg side_mm axial_mm -5 -0.01107 0.38053 0 +0.00000 0.00000 5 +0.01107 0.38053 20 +0.70457 6.03074'
        'dx delta dy gap +0.50 +1.875000 +1.00 -0.875000 +0.05 +0.107625 +0.10 -0.007625 -0.20 -0.288000 -0.40 -0.112000 +0.00 +0.000000 +0.00 +0.000000'
        'actual dx = 0 delta = 0 dy = 1.11e-16'
        'dy = 0.100000 estimate = 3.100000 direct = 3.098387'
        'dr_cm dV_cm3 delta_cm3 -0.1 -125.6637 -124.4113 +0.1 +125.6637 +126.9245 estimate = 3.000 %'
        'dU_V dh_mm delta_mm -0.02 -0.000 +0.040 +0.02 +0.000 +0.040'
        'nominal 0.40000 W estimate 0.00800 W percent 2.000 % ends -0.00796 +0.00804 W covers both = 0'
        'root_ohm algebra res_A 5.429250 5.429250 +1.7e-17 6.630750 6.630750 +1.7e-17'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'linear310.m'),notes,expected, ...
        '第二篇 3.10　线性近似与微分',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('LINEAR310_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % 每次只在本函数内执行一段，不借用上次运行的中间量。
    [R,U,P,L,I,M,r,t,f,s,a,d,z,h,e,b,u,g,v,x] = deal([]);
    [change,dy,dx,dr,dV,delta,est,ref,err,gap,m,test,pct,side,along,dh,tol]=deal([]);
    evalc(code);
    switch index
        case 1
            assert(max(abs(ref.^3-(1000+60*t)))<1e-10 && all(est>ref))
        case 2
            assert(abs(m-1/6)<eps && all(abs(f(x).^2-u)<1e-13))
        case 3
            assert(max(abs(err-test))<1e-13 && all(err>=0))
        case 4
            assert(L(a)~=f(a) && M(a)==f(a) && L(4)==3)
        case 5
            for b=tol
                bounds=(3+[-1 1]*sqrt(6*b)).^2-5;
                found=[fzero(@(x)e(x)-b,[-5 4]),fzero(@(x)e(x)-b,[4 20])];
                assert(max(abs(bounds-found))<1e-12)
                assert(all(e(bounds)==b) && e(4)<b && all(e(bounds+[-1 1]*1e-4)>b))
            end
        case 6
            assert(isequal(find(e<b),[2 3]) && isequal(find(e<=b),[2 3 5 6]))
        case 7
            assert(sin(d)<0 && abs(sind(d)-sin(t))<1e-14)
        case 8
            assert(side(1)==-side(3) && along(1)==along(3))
            assert(max(abs((s*t-side).^2+(s-along).^2-s^2))<1e-9)
        case 9
            assert(max(abs(gap+dx.^2.*(3+dx)))<1e-14 && all(gap<=0))
        case 10
            assert(z==a && 2*dx>0 && f(z)-f(a)==0)
        case 11
            assert(abs(y+dy-3.1)<1e-14 && y+dy>sqrt(a+dx+5))
        case 12
            assert(abs(pct-3)<1e-12 && change(2)>dV(2) && abs(change(1))<dV(2))
            assert(max(abs(change-dV-4*pi*dr.^2.*(r+dr/3)))<1e-10)
        case 13
            assert(all(dh==0) && max(abs(change-.04))<1e-12)
        case 14
            assert(abs(est-.008)<1e-14 && abs(delta(1))<est && delta(2)>est)
            assert(abs(delta(2)-est-b^2/R)<1e-14)
        case 15
            assert(all(abs(ref-z)<1e-12) && all(abs(g(z))<1e-12))
            assert(all(g(z+[-1 1]*1e-6)>0) && all(g(z+[1 -1]*1e-6)<0))
    end
end
