function [blocks,outputs,logText] = check_review3b()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '中行导数为零。左右两行对照差商，检查余弦收到的实参。'
        '第二列只列乘积法则的第二项。第三列才是与差商对照的导数。'
        '中间两列随步长减小仍分居零的两侧，末列把两支的差别抵消了。'
        '首列为正步长。后两列分别从左、从右靠近零，符号相反。'
        '第一行的横坐标对纵坐标的导数为零。第二行的两种斜率互为倒数。'
        '中行是原函数的零点。对数法的中间量失效，直接用积法则仍有值。'
        '第一行和末行的商都失效。右列用双曲正切直接计算。'
        '第二行和第四行不参与计算。首行原商虽负，仍有真实斜率。'
        '第二列是外层收到的数。只有后两行允许套用导数公式。'
        '第二列从右靠近零，第三列从左靠近右端点。两个单侧斜率都有限。'
        '把同一个解析值重复三次，末列用原函数三点计算二阶差商。'
        '首列标明上下两支。中间两列为一阶和二阶导数，末列为代回值。'
        '列名下的首行是零阶。每次都要乘新的负偶数。'
        '分母里的角为三倍弧度。中列是原式，右列把结果放大九倍。'
        '首列是偏移量。中间一行在切点，前后两行比较曲线和切线。'
        '第二行的切线斜率为零。相应法线竖直，末列保留缺失标记。'
        '横坐标按圆周率的倍数显示。两处高度相反，斜率都接近零。'
        '前两行是原配对，后两行交换纵坐标。只看残差无法分辨。'
    };
    expected = {
        'x d s -0.5 1.0892 1.0892 0.0 0.0000 0.0000 0.5 -1.0892 -1.0892'
        'x b d s -4 -0.5774 1.5170 1.5170 4 0.5774 1.6245 1.6245'
        'h left right center 0.100 -2.000 2.000 0.000 0.010 -2.000 2.000 0.000 0.001 -2.000 2.000 0.000'
        'h left right 1e-02 0.90440 -0.90440 1e-03 0.90072 -0.90072 1e-04 0.90036 -0.90036'
        'y x dx/dy dy/dx 1 1.0000 0.0000 NaN 2 0.6733 -0.2983 -3.3525'
        'x log rule product 0 -0.609375 -0.609375 1 NaN -0.000000 2 -0.019934 -0.019934'
        'x ratio direct -400 NaN -2.00000 0 0.00000 0.00000 1 1.92806 1.92806 400 NaN 2.00000'
        'x ok d -2 1 -1.000 -1 0 NaN 0 1 1.000 1 0 NaN 2 1 0.333'
        'x u ok d 0.0 0.000 0 NaN 0.5 1.175 1 4.999 1.0 3.627 1 2.158'
        'h at 0 at pi/2 1e-02 -0.91181 0.91181 1e-04 -0.90932 0.90932 1e-06 -0.90930 0.90930'
        'h exact est 0.100 1.717706 1.702585 0.010 1.717706 1.717555 0.001 1.717706 1.717705'
        'y p d r 1 -0.50 -2.25 0 -1 0.50 2.25 0'
        'n derivative 0 1 1 -2 2 8 3 -48 4 384'
        't y 9y -0.100 0.104680 0.942117 -0.010 0.111046 0.999417 0.001 0.111110 0.999994 0.010 0.111046 0.999417 0.100 0.104680 0.942117'
        'h curve line -0.02 0.85621 0.85392 0.00 0.75000 0.75000 0.02 0.64859 0.64608'
        'x tangent normal 2.0000 -0.8333 1.2000 1.0690 0.0000 NaN'
        'x/pi y m 0.1667 2.00 0.00e+00 1.1667 -2.00 2.22e-16'
        'x y e m -2.62 1.31 -2e-15 0.667 2.62 -1.31 -2e-15 0.667 -2.62 -1.31 -2e-15 -0.667 2.62 1.31 -2e-15 -0.667'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'review3b.m'),notes,expected, ...
        '第二篇 第 3 章复习',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('REVIEW3B_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    evalc(code);
    switch index
        case 1
            assert(max(abs(d-s))<1e-7 && d(1)>0 && d(3)==-d(1) && d(2)==0)
        case 2
            assert(max(abs(d-s))<1e-8 && max(abs(b-[-1 1]/sqrt(3)))<1e-14)
        case 3
            assert(max(abs([l+2 r-2 s]))<1e-7)
        case 4
            assert(all(l==-r) && abs(l(end)-2*sqrt(2)/pi)<1e-4)
        case 5
            assert(all(abs(y+log(y)-x.*y.^2)<1e-13) && isnan(d(1)) && abs(d(2)+4/(.5+log(2)))<1e-13)
        case 6
            assert(isnan(b(2)) && d(2)==0 && abs(d(1)+39/64)<1e-14 && max(abs(b([1 3])-d([1 3])))<1e-14)
        case 7
            assert(isequal(isnan(b),logical([1 0 0 1])) && max(abs(d-[-2 0 2*(exp(4)-1)/(exp(4)+1) 2]))<1e-14)
        case 8
            assert(isequaln(d,[-1 NaN 1 NaN 1/3]))
        case 9
            assert(isnan(d(1)) && all(d(2:3)>2) && max(abs(d(ok).^2.*(u(ok).^2-1)-4*(u(ok).^2+1)))<1e-12)
        case 10
            assert(max(abs([p(end)+sin(2) q(end)-sin(2)]))<1e-6)
        case 11
            assert(abs(d-sqrt(2)*(2-pi/4))<1e-14 && abs(s(end)-d)<2e-6)
        case 12
            assert(all(x.^4+2*y.^4==3) && isequal(d,[-2.25 2.25]) && all(r==0))
        case 13
            assert(isequal(d,[1 -2 8 -48 384]))
        case 14
            assert(abs(9*y(3)-1)<1e-5 && max(abs(y(1:2)-y(5:-1:4)))<1e-14)
        case 15
            assert(abs(m+3*sqrt(3))<1e-13 && abs(y(2)-z(2))<1e-14 && all(y([1 3])>z([1 3])))
        case 16
            assert(max(abs(x.^2+x.*y+2*y.^2-8))<1e-13 && abs(m(1)*n(1)+1)<1e-14 && m(2)==0 && isnan(n(2)))
        case 17
            assert(max(abs([x/pi-[1 7]/6 y-[2 -2] m]))<1e-14)
        case 18
            assert(max(abs(e))<1e-13 && max(abs(m-[2 2 -2 -2]/3))<1e-14)
    end
end
