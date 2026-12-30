function [blocks,outputs,logText] = check_extra3c()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '按入射高度逐行读出反射路程和交点横坐标。末行与第二行的入射高度互为相反数。'
        '前两行从基点左侧取样，后两行从右侧取样。中间两列是各自的差商，末列是两者的商。'
        '左列为偏移量，居中一列用三个正弦值直接相减，右列先把二阶差分化成乘积。'
        '前两列给切点横坐标和斜率。把未配对的零点代入切线，三行的末列都应为零。'
        '后三列依次取临界解左侧、临界解和右侧的位置。比较同一行的符号，再沿中间一列读参数变化。'
        '首列为输入，后两列分别给出两个底数下的指数值减去直线高度的结果。第二行有一个负数。'
        '首列是自变量的弧度数。第二列从原式取两点算差商，第三列在中间位置代入导数公式。'
        '每行检验一个点，只有通过次数和判别式两项检查的行才计算两条切线的斜率积。'
        '把每行最后两列合在一起读。三处斜率相等，只有左右两个切点还给出相同的纵截距。'
        '逐行读出切点坐标和共点条件的残差。中间行对应竖直法线，末行另验三个横坐标之和。'
        '中间两行的截距符号相反，到最近格点的垂距相等。末列检验半径缩到 0.099 后能否相遇。'
        '第三行把浸入高度推到锥高，读取完全没入前的极限。单列的最后一行给没入后的水位速度。'
        '中间一列只计湿润侧面积，末列给各液深的平衡注液流量。两行使用同一个渗漏系数。'
    };
    expected = {
        'h s xR 2.00 2.3094 -2.3094 1.00 2.0656 -2.0656 0.25 2.0039 -2.0039 -1.00 2.0656 -2.0656'
        'h df dg q -1e-02 1.9999 2.9554 0.6767 -1e-05 2.0000 3.0000 0.6667 1e-05 2.0000 3.0000 0.6667 1e-02 1.9999 3.0455 0.6567'
        'h raw alt 1e-02 -2.069e+00 -2.068808 1e-05 -2.000e+00 -2.000069 1e-08 -1.665e+00 -2.000000 1e-10 5.551e+03 -2.000000'
        'u m c yc 0.0 -4.00 5 0.0 1.5 -12.25 2 0.0 3.5 -2.25 -2 0.0'
        'k left center right 3.998 0.1299 0.0165 0.4100 4.039 0.1182 0.0000 0.3866 4.079 0.1065 -0.0165 0.3633'
        'x lnA=2 lnA=2.1 -1.00 1.135335 1.122456 -0.01 0.000199 -0.000781 0.00 0.000000 0.000000 1.00 4.389056 5.166170'
        'x_rad diff formula 0.000 0.444444 0.444444 0.785 0.800000 0.800000 1.571 4.000000 4.000000'
        'X Y ok product 4.472 2 1 1.0000 3.000 5 1 -1.0000 5.000 3 0 NaN 4.000 0 0 NaN'
        'x y m b -2 -11 3 -5 0 11 3 11 2 1 3 -5'
        't y residual -1.0 2.0 0.00e+00 0.0 0.0 0.00e+00 1.0 2.0 0.00e+00 sum = 0'
        'c k d hit 0.000 0 0.000 1 0.125 -1 0.100 0 -0.125 1 0.100 0 0.250 -1 0.000 1'
        'h_cm up_cm/s wrong_cm/s 6.0 0.19780 0.18000 11.9 1.09610 0.70805 12.0 1.12500 0.72000 after = 0.000 cm/s'
        'h_cm S_cm2 Q_cm3/min 8.0 112.397 15.5664 4.0 28.099 3.8916'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'extra3c.m'),notes,expected, ...
        '第二篇 第 3 章附加题',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('EXTRA3C_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [A,C,D,S,X,Y,a,after,alt,b,c,d] = deal([]);
    [df,dg,dh,dx,dy,err,f,g,gap,h,hit,holdQ] = deal([]);
    [k,kc,m,n,net,ok,p,prodM,q,qin,r,raw] = deal([]);
    [s,t,u,up,wrong,x,xr,y,yc] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(all(s>0) && max(abs(xr+8./u))<1e-13 && max(abs(dx.^2+dy.^2-1))<1e-13)
        case 2
            assert(all(dg>0) && q(2)>2/3 && q(3)<2/3 && max(abs(q(2:3)-2/3))<2e-5)
        case 3
            assert(abs(raw(1)-alt(1))<1e-10 && abs(alt(end)+2)<1e-8 && abs(raw(end)+2)>1)
        case 4
            assert(all(m==-((b-a)/2).^2) && all(yc==0) && all(polyval(p,c)==0) && all(c~=u))
        case 5
            assert(all(r(:,1)>0) && all(r(:,3)>0) && r(1,2)>0 && r(3,2)<0 && abs(r(2,2))<1e-14)
        case 6
            assert(all(gap(1,:)>=0) && all(gap(2,[1 3 4])>=0) && gap(2,2)<0)
        case 7
            assert(max(abs(d-g))<1e-7 && max(abs(g-[4/9 4/5 4]))<1e-13)
        case 8
            assert(isequal(ok,[true true false false]) && max(abs(prodM(1:2)-[1 -1]))<1e-13 && all(isnan(prodM(3:4))))
        case 9
            assert(isequal(y,[-11 11 1]) && all(m==3) && isequal(b,[-5 11 -5]))
        case 10
            assert(isreal(t) && max(abs(t-[-1;0;1]))<1e-12 && max(abs(err))<1e-12)
        case 11
            assert(all(3*m-4*n==k) && isequal(hit,[true false false true]) && all(d<=0.1) && all(d(2:3)==0.1))
        case 12
            assert(max(abs(100*up-A.*(up+2)))<1e-12 && up(end)==1.125 && wrong(end)==0.72 && after==0)
        case 13
            assert(abs(holdQ(1)-(3+4*pi))<1e-12 && abs(4*holdQ(2)-holdQ(1))<1e-12 && k>0)
    end
end
