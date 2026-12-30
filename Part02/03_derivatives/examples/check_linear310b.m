function [blocks,outputs,logText] = check_linear310b()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '第一行给出基点处的斜率。向右移动时，负斜率使微分为负。'
        '在弧度制下，负斜率乘以负步长，微分为正。'
        '第一行中的斜率为正，第二行的负号来自向左的步长。'
        '第一行的分母取自原来的横坐标。微分的大小是步长大小的 1.25 倍。'
        '向右移，曲线和切线都下降。末行给出的下降幅度更大。'
        '新位置在左边。实际增量和微分都为正，切线高于曲线。'
        '左右方向由第一行决定。末行比第二行更接近零，低估了下降量。'
        '步长相同时，第二行的实际增量大于末行的微分。'
        '末列是绝对误差。步长缩小到五分之一，误差缩小得更多。'
        '第二列是实际增量，第三列是微分。向右走时，两次都低估了增量。'
        '两次实际增量都更负。末列取绝对值，只比较误差大小。'
        '两次的实际增量都大于微分，第二次的差别要看末列的科学记数法。'
        '正步长使近似值超过 81，末行是负数，说明结果低估了四次幂。'
        '原数变大，倒数减小。末行的负号表示估得偏小。'
        '从 216 往左走 1，结果比 6 略小，末行的正号表示估得偏大。'
        '近似值略小于 9，仍比直接开方的结果大。'
        '切线给出小于 1 的值。末行给出相对直接计算的带符号偏差。'
        '第一行与第二行都按弧度计算。第三行给出近似值减去函数值。'
        '对数近似值为负。末行是正数，说明估计比直接取对数更接近零。'
        '切线估计和直接开方保留三位小数相同，看末行可直接辨别偏差方向。'
        '分母增加时，倒数减小。末行负号表明切线给出的值稍小。'
        '每行对应一个横坐标。后三列都是绝对误差，换一个位置，最小的那一列也会变。'
    };
    expected = {
        'slope = -0.20000000 dy = -0.03000000'
        'slope = -3.14159265 dy = +0.03141593'
        'slope = +0.60000000 dy = -0.12000000'
        'slope = -1.25000000 dy = -0.05000000'
        'dx = +0.500000 change = -0.250000 dy = -0.500000'
        'dx = -0.500000 change = +0.375000 dy = +1.000000'
        'dx = -0.375000 change = -0.500000 dy = -0.375000'
        'dx = +0.500000 change = +0.648721 dy = +0.500000'
        'dx change dy abs_err 0.10 0.26410 0.20000 6.41e-02 0.02 0.04243 0.04000 2.43e-03'
        'dx change dy abs_err 0.10 0.34986 0.30000 4.99e-02 0.02 0.06184 0.06000 1.84e-03'
        'dx change dy abs_err 0.10 -0.01671 -0.01667 4.66e-05 0.02 -0.00334 -0.00333 1.85e-06'
        'dx change dy abs_err 0.10 -0.01247 -0.01250 2.97e-05 0.02 -0.00250 -0.00250 2.48e-07'
        'approx = 81.216000000 value = 81.216216096 error = -2.1610e-04'
        'approx = 0.199600000 value = 0.199600798 error = -7.9840e-07'
        'approx = 5.990740741 value = 5.990726415 error = +1.4326e-05'
        'approx = 8.988888889 value = 8.988882022 error = +6.8672e-06'
        'approx = 0.960000000 value = 0.960789439 error = -7.8944e-04'
        'approx = 0.484885005 value = 0.484809620 error = +7.5385e-05'
        'approx = -0.030000000 value = -0.030459207 error = +4.5921e-04'
        'approx = 5.005000000 value = 5.004997502 error = +2.4975e-06'
        'approx = 0.049750000 value = 0.049751244 error = -1.2438e-06'
        'x f g h -0.1667 0.0787 0.1065 0.1931 0.3333 0.3704 0.7183 0.3069'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'linear310b.m'),notes,expected, ...
        '第二篇 3.10　线性近似与微分　练习 U19～U40',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('LINEAR310B_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % 每次仅执行一段清单。预先声明写入目标，以免与函数同名。
    [m,x,dx,dy,f,change,gap,tab,a] = deal([]);
    [approx,value,err,L,g,h] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(m==-0.2 && abs(dy+0.03)<eps)
        case 2
            assert(abs(m+pi)<1e-13 && abs(dy-pi/100)<eps)
        case 3
            assert(m==3/5 && abs(dy+3/25)<eps)
        case 4
            assert(m==-5/4 && abs(dy+1/20)<eps)
        case 5
            assert(abs(change-(-1/4))<1e-14)
            assert(dy==-1/2 && f(x)==2)
        case 6
            assert(abs(change-(3/8))<1e-14)
            assert(dy==1 && f(x)==2)
            assert(f(0.6)>f(x+dx))
        case 7
            assert(abs(change-(-1/2))<1e-14)
            assert(dy==-3/8 && f(x)==2)
            assert(~isreal(f(x-0.6)) && abs(m*(-0.6)+0.6)<eps)
        case 8
            assert(abs(change-(sqrt(exp(1))-1))<1e-14)
            assert(dy==1/2 && f(x)==2)
        case 9
            assert(isequal(size(tab),[4 2]) && gap(2)<gap(1))
            assert(max(abs((change-dy)-(6*dx.^2+4*dx.^3+dx.^4)))<2e-15)
        case 10
            assert(isequal(size(tab),[4 2]) && gap(2)<gap(1))
            assert(max(abs((change-dy)-(expm1(3*dx)-3*dx)))<2e-15)
        case 11
            assert(isequal(size(tab),[4 2]) && gap(2)<gap(1))
            assert(max(abs((change-dy)-(-dx./(sqrt(9-dx)+3)+dx/6)))<2e-15)
        case 12
            assert(isequal(size(tab),[4 2]) && gap(2)<gap(1))
            assert(max(abs((change-dy)-(dx.^3./(8*(4+2*dx+dx.^2)))))<2e-15)
            assert(gap(2)>0 && strcmp(sprintf('%.5f',change(2)),sprintf('%.5f',dy(2))))
        case 13
            assert(abs(approx-81.216)<1e-13 && err<0)
        case 14
            assert(abs(approx-0.1996)<eps && err<0)
        case 15
            assert(abs(approx-(6-1/108))<1e-14 && err>0)
        case 16
            assert(abs(approx-(9-1/90))<1e-14 && err>0)
        case 17
            assert(approx==0.96 && err<0)
        case 18
            assert(abs(approx-(0.5-sqrt(3)*pi/360))<1e-14 && err>0)
            assert(f(a)+m<0 && value>0)
        case 19
            assert(abs(approx+0.03)<eps && err>0)
        case 20
            assert(abs(approx-5.005)<1e-14 && err>0)
        case 21
            assert(abs(approx-0.04975)<eps && err<0)
        case 22
            assert(isequal(size(err),[3 2]))
            caught = false;
            try
                ignored = [f;g;h]-L.'; %#ok<NASGU>
            catch problem
                caught = strcmp(problem.identifier,'MATLAB:sizeDimensionsMustMatch') ...
                    || strcmp(problem.identifier,'MATLAB:dimagree');
            end
            assert(caught)
            [~,best] = min(err);
            [~,worst] = max(err);
            assert(isequal(best,[1 3]) && isequal(worst,[3 2]))
            assert(max(abs(err(1,:)-[17/216 10/27]))<1e-14)
    end
end
