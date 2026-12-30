function [blocks,outputs,logText] = check_family305()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '三列对应三个点。第一行用 c = 0，第二行用 c = 2。要同时落在两条曲线上，同一列都应为零。'
        '步长每次缩至十分之一。中列数相邻值异号的区间，右列数直接采到零的位置。'
        '同号的两端之间又取了一点。中间值为负，两边各能找到一个根。'
        '把九个点按 y 从小到大编号。这里先列远离小窗口的五个点，下一例列其余四点。'
        '前四行按编号列出局部的 x 和 y。末两行按列读。1 表示九点的绝对残差都小于十的负八次方。'
        '前两行显示完全相同。第三行先检查原值，再检查舍入后的值。末行是舍入后的带符号残差。'
        '横坐标固定为 0.4。右列只列上方的交点，另一个纵坐标与它互为相反数。'
        '先查中列分母，再读右列。负数没有实平方根。NaN 表示程序在分母为零处跳过了除法。'
        'R 是原式左边减右边。中间三行都满足原式，但分式在 x = 1 时算出 NaN。'
        'R 先判断点是否在曲线上。后两列是求导后两个系数。最后两行不能作相同的判断。'
        '前两列残差对应公共点。试探点只在第一条曲线上，换成另两个参数时都不再满足原式。'
        '在大方窗的右边界取 x = 6，求上方的交点。末列的 1 表示代回原式通过。'
    };
    expected = {
        'size = 2 by 3 c P1 P2 P3 0 0 -17 0 2 -18 -15 110'
        'step changes zeros 0.100 5 0 0.010 7 0 0.001 9 0'
        'y p(y) -1.100 +0.00094384 -1.097 -0.00145803 -1.090 +0.02550520 roots -1.0995549 -1.0958446'
        'count = 9 id x y 1 1.998440 -8.936596 2 -2.736788 -8.879357 3 -7.452535 -7.798252 4 -7.809569 -4.819604 9 -7.983105 1.467465'
        '5 -0.279826 -1.099555 6 0.269461 -1.095845 7 0.226854 -0.920192 8 -0.232932 -0.918065 c 0 2 5 10 -3 ok 1 1 1 1 1'
        'x = 1.998440 y = -8.936596 x = 1.998440 y = -8.936596 under 1e-8: 1 0 rounded R = -3.139e-04'
        'c y^2 upper y 1.00 0.724138 0.850963 0.00 0.840000 0.916515 -0.25 0.875000 0.935414 -4.00 2.333333 1.527525'
        'x d y^2 0.0 1.0000 1.000 1.0 0.7500 0.000 1.5 0.4375 -2.857 2.0 0.0000 NaN 3.0 -1.2500 6.400'
        'x y R ratio 0.0 1.0 0 1 1.0 0.0 0 NaN 1.0 1.0 0 NaN 1.0 2.0 0 NaN 1.5 -1.0 0 1'
        'x y R A B 0 1 0 0 1 1 0 0 1 0 1 1 0 0 0 0 0 -1 0 0'
        'c left right test 0 0.0000 0.0000 0.0000 2 0.0000 0.0000 0.0050 5 0.0000 0.0000 0.0125'
        'c y check -0.0625 5.0596 1 -0.2500 2.0000 1 -1.0000 0.9562 1'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'family305.m'),notes,expected, ...
        '第二篇第 3 章　隐式曲线族',nargout~=1,here);
    if nargout ~= 1
        verifyPoints(blocks)
        fprintf('FAMILY305_OK sections=%d\n',numel(blocks))
    end
end

function verifyPoints(blocks)
    % 另选端点，用展开式独立回代，不能只比较六位显示值。
    x = []; y = []; ok = []; R = []; A = []; B = [];
    evalc(blocks(5).code);
    assert(isequal(size(x),[1 9]) && isequal(size(y),[1 9]) && all(ok))
    endpoints = [-9 -8.9 -8 -6 -2 -1.097 -1 -0.919 0 2];
    assert(all(y>endpoints(1:end-1) & y<endpoints(2:end)))
    g = (endpoints+1).^2.*(endpoints+9);
    signs = sign((endpoints.^2-16*g).^2-4*g.^3);
    assert(isequal(signs,(-1).^(0:9)))
    left = y.^2-2*x.^3-16*x.^2;
    right = y.^3+11*y.^2+19*y+9-x.^2;
    assert(max(abs(left))<1e-8 && max(abs(right))<1e-8)
    assert(max(abs(left+7*right))<1e-8)
    assert(nnz(abs(x)<0.4 & abs(y+1)<0.18)==4)
    assert(nnz(y> -1.10 & y< -1.09)==2)
    % 分母同为零，原式可能保留整线，也可能没有解。
    u = [-2 -1 0 1 2];
    assert(all(1+u.^2-u.^2==1) && all(4+u.^2-u.^2~=1))
    evalc(blocks(10).code);
    assert(isequal(R,[0 0 0 -1]) && isequal(A,[0 1 0 0]) && isequal(B,[1 0 0 0]))
    % T1 检查两点和试探点。T2 用外支与对角线的交点核对视窗。
    evalc(blocks(11).code);
    assert(isequal(size(R),[3 3]) && all(R(:,1:2)==0,'all'))
    assert(R(1,3)==0 && all(R(2:3,3)>0))
    evalc(blocks(12).code);
    a = sqrt(16+8*sqrt(3));
    assert(a>3 && a<6 && abs(2*a^2-a^4/16-4)<1e-12)
    assert(isequal(size(y),[1 3]) && all(abs(y.^2-[25.6 4 32/35])<1e-12))
end
