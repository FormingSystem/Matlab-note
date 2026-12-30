function [blocks,outputs,logText] = check_approx310()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '同一横坐标比较两列函数值。最后一列是新曲线的斜率，与给定的整段直线逐点相符。'
        '输入按弧度计。末两列是直线和抛物线的绝对误差。到三弧度，较小的数换到了前一列。'
        '首列是左右两个边界的近似值。右列用未舍入的根回代，不能据残差的正负决定端点归属。'
        '第一笔在零弧度。末行是首个超过限值的采样点，上一行仍合格。连续边界在两行之间。'
        '第一行按函数值、一阶导数、二阶导数排列。下表第二列才是送给多项式的局部坐标。'
        '第一行的三种算法给出不同结果。末两行显示中心仍为整数，以及混合拼接时丢掉的负偏移。'
        '后两列都是近似值减去根式的值。二次近似在基点左边偏高，到了右边变成偏低。'
        '左端点仍能求函数值。末行比较离中心很远的两种估计，切线给出的数更接近原值。'
        '从上往下按阶数递增。最后一列是升幂系数，倒过来才是求值需要的顺序。'
        '只取一作为输入，三种写法给出相同的和。看最后一行，三种结果已经分开。'
        '每行对应一个阶数。五弧度处四个估值都超出了指定视窗的纵轴范围。'
        '中列是每个多项式在二十一个角度上的最大绝对误差。末列给出这个误差对应的角度。'
        '角度只取到两弧度。最后两行没有超限样点，保留缺失标记，不能把它当成零弧度。'
        '前三行对应标定点的电压、斜率和二阶导数。最后一行逐项核对给定的三个数。'
        '第三列是正确估计，末列先用无符号数作差。低于中心的那笔读数被错当成了中心。'
        '三阶和五阶各占一行。最后一格表示五个采样角中没有一个使五阶近似的误差超过限值。'
    };
    expected = {
        'x L P slope 1.8 6.40 6.38 3.2 2.0 7.00 7.00 3.0 2.2 7.60 7.58 2.8'
        'x cos x |L-f| |P-f| 0.0 1.0000 0.0000 0.0000 0.5 0.8776 0.1224 0.0026 1.0 0.5403 0.4597 0.0403 2.0 -0.4161 1.4161 0.5839 3.0 -0.9900 1.9900 2.5100'
        'x_rad residual -1.261242428 +8.327e-17 +1.261242428 +8.327e-17'
        'index rad error 127 1.26 0.0996169 128 1.27 0.1027309'
        'at a: 3 4 -4 x z P 5 -1 -3 6 0 3 8 2 3'
        'z late P rawArg lateP -1 0 -3 -27 3 0 0 3 -45 3 2 2 3 -93 3 raw cast only: 0 mixed offset: 0'
        'x L-f P-f 3.7 +4.23759e-04 +7.09258e-06 4.6 +1.61332e-03 -5.33436e-05'
        'x f L P -5 0.0 1.5000 1.1250 4 3.0 3.0000 3.0000 11 4.0 4.1667 3.9398 31 6.0 7.5000 4.1250'
        'k d k! b 0 1 1 +1.000000 1 0 1 +0.000000 2 -1 2 -0.500000 3 0 6 +0.000000 4 1 24 +0.041667 T4(1) = 0.54166667'
        'x T4 asc short 0 1.0000 0.0417 1.0000 1 0.5417 0.5417 0.5417 2 -0.3333 14.0417 0.1667'
        'n Tn(1) Tn(5) 2 0.5000000 -11.500000 4 0.5416667 14.541667 6 0.5402778 -7.159722 8 0.5403026 2.528398'
        'n max_error at_rad 2 11.783662 5.00 4 14.258004 5.00 6 7.443384 5.00 8 2.244736 5.00'
        'n first_rad 2 0.75 4 1.50 6 NaN 8 NaN'
        'U +1.500 V dU +0.020 V/code d2U -0.002 V/code^2 match 1 1 1'
        'code z U_V late_V 99 -1 1.479 1.500 100 0 1.500 1.500 102 2 1.536 1.536'
        'n max_error first_rad 3 0.00813765 0.75 5 0.00019568 NaN'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'approx310.m'),notes,expected, ...
        '第二篇 探索专题　多项式近似',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('APPROX310_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % 原坐标展开、代换恒等式和逐项递推都独立于输出格式。
    [x,z,P,L,slope,E,lo,hi,k,err,test,p,ok,wrong,late,bad,f,t,d,b] = deal([]);
    [center,mixed,short,Y,idx,peak,first,v,U] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(max(abs(P-(5*x-x.^2/2-1)))<1e-13 && all(L>=P))
            assert(max(abs(slope-(5-x)))<1e-14)
        case 2
            assert(all(P<=f) && abs(P(3)-f(3))<abs(1-f(3)))
            assert(abs(P(end)-f(end))>abs(1-f(end)))
        case 3
            assert(lo<0 && hi>0 && abs(lo+hi)<1e-12 && all(abs(E(x)-0.1)<1e-12))
            assert(all(E(x+[-1 1]*1e-6)>0.1) && all(E(x-[-1 1]*1e-6)<0.1))
        case 4
            assert(k==128 && all(err(1:k-1)<=0.1) && err(k)>0.1)
        case 5
            assert(isequal(test,[3 4 -4]) && isequal(polyval(p,z),-2*x.^2+28*x-93))
        case 6
            assert(isequal(z,[-1 0 2]) && isequal(late,[0 0 2]))
            assert(all(ok~=wrong) && isequal(find(ok~=bad),1))
            assert(isa(mixed,'uint8') && mixed(2,1)==0 && z(1)==-1)
            assert(double(5)-center==0 && double(5)-double(center)==-1)
        case 7
            assert(max(abs(x-[3.7 4.6]))<1e-14 && all(abs(P-f)<abs(L-f)))
            assert(P(1)>f(1) && P(2)<f(2))
        case 8
            assert(max(abs(P-t+(t-3).^3.*(t+9)/216))<1e-13)
            assert(P(1)==9/8 && abs(P(end)-t(end))>abs(L(end)-t(end)))
        case 9
            for j = 1:numel(d)
                assert(abs(polyval(p,0)-d(j))<1e-14)
                p = polyder(p);
            end
        case 10
            a = [polyval(p,x);polyval(b,x);polyval(short,x)];
            assert(max(a(:,2))-min(a(:,2))<1e-14 && numel(unique(a(:,3)))==3)
        case {11,12}
            ref = ones(numel(x),4);
            term = ones(size(x));
            for j = 1:4
                term = -term.*x.^2/((2*j-1)*(2*j));
                ref(:,j:4) = ref(:,j:4)+term;
            end
            assert(isequal(size(Y),size(ref)) && max(abs(Y-ref),[],'all')<5e-14)
            if index==11
                assert(all(abs(Y(2,:))>1.4))
            else
                assert(all(idx==21) && peak(2)>peak(1))
                assert(max(abs(peak-max(abs(ref-cos(x)),[],1)))<5e-14)
            end
        case 13
            assert(isequaln(first,[0.75 1.5 NaN NaN]))
        case 14
            assert(isequal(v,[1.5 0.02 -0.002]))
        case 15
            assert(max(abs(U-[1.479 1.5 1.536]))<1e-14 && isequal(find(U~=late),1))
        case 16
            y = x-x.^3/6;
            assert(isequal(size(E),[5 2]) && isequaln(first,[0.75 NaN]))
            assert(max(abs(Y-[y y+x.^5/120]),[],'all')<1e-14)
            assert(all(E(1:3,1)<1e-3) && E(4,1)>1e-3 && peak(2)<1e-3)
    end
end
