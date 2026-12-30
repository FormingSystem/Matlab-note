function [blocks,outputs,logText] = check_extra3b()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '横坐标为零时两条切线仍能作比较。最后两列分别查交点和垂直条件。'
        '每行给出一条公切线的两处切点。最后一行两点重合，仍要计一条直线。'
        '第二个求值点的分母恰为一。比较两行回显，检查分母的幂指数是否比求导阶数多一。'
        '每行按同一个曲柄转角计算连杆角速度和滑块速度。两次位置相同，末列符号相反。'
        '前两行的第三个切点在指定区间内。末行把它移到区间外，距离比之和大于一。'
        '从第零阶原函数读起，留意第三阶到第四阶之间的符号变化。每行的相位都不同。'
        '末行计划步长仍非零，横坐标却已重合。最后一列一直从计划步长直接计算。'
        '每行是同一个切点的四项截距。点向右移动时，两个横截距的变化方向相反。'
        '选同一个步长横向比较两列。两边都得到负数，但靠近的斜率并不相同。'
        '前两组共有三个交点。最后一行另选垂直直线，检查分母为零时能否得到直角。'
        '比较两行的横向分量。若把入射方向颠倒，反射后也水平，横向分量却变成负数。'
    };
    expected = {
        'x y c res s 0 0 0 0 0 -1 2 -5 0 0'
        'px py qx qy err 2.598 1.5 0.866 4.5 0 -2.598 1.5 -0.866 4.5 0 0.000 3.0 -0.000 3.0 0'
        'x derivative 1 2.84002e+20 -1 1.57879e+36'
        'a_rad rad/s x_mm mm/s 1.047 -1.952 111.566 -377.198 -1.047 -1.952 111.566 377.198'
        't ra rb sum -1 0.80 0.20 1.00 1 0.40 0.60 1.00 4 0.20 1.20 1.40'
        'n d_at_0 0 0.0000 1 4.0000 2 24.0000 3 44.0000 4 -336.0000'
        'h ok raw alt 0.001 1 -1.998001 -1.998001 1e-06 1 -1.999998 -1.999998 1e-16 0 NaN -2.000000'
        'u xT yT xN yN 3 8.33 3.75 1.92 -4.267 4 6.25 5.00 2.56 -3.200'
        'h p q -0.001 -2.619965 -0.756148 -1e-06 -2.614580 -0.756802 1e-06 -2.614569 -0.756803 0.001 -2.609164 -0.757456'
        'm1 m2 angle_deg 4 -4 28.072 3 0 71.565 -3 0 71.565 2 -0.5 90.000'
        'dx dy in -0.60 0.80 out 1.00 0.00'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'extra3b.m'),notes,expected, ...
        '第二篇 第 3 章附加题',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('EXTRA3B_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [L,a,alt,c,d,da,db,deg,err,f,g,h] = deal([]);
    [k,m1,m2,n,ok,p,pa,pb,phi,px,py,q] = deal([]);
    [qx,qy,r,ra,raw,rb,res,s,u,ux,uy,v] = deal([]);
    [w,x,xn,xt,y,yn,yt,z] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isequal(c,[0 -5]) && isequal(y,[0 2]) && all(res==0 & s==0))
        case 2
            assert(all(abs(err)<1e-13) && all(abs(px.^2+py.^2-9)<1e-13) && all(abs(qx.^2+(qy-4).^2-1)<1e-13) && isequal(qy,[4.5 4.5 3]))
        case 3
            assert(abs(d(1)/2.840021263845305e20-1)<1e-13 && abs(d(2)/d(1)/3^33-1)<1e-13)
        case 4
            assert(max(abs(da+60*pi/sqrt(9325)))<1e-12 && max(abs(x-(15+sqrt(9325))))<1e-12 && max(abs(v-[-377.197969983307 377.197969983307]))<1e-9)
        case 5
            assert(all(abs(ra-[0.8 0.4 0.2])<1e-12) && all(abs(rb-[0.2 0.6 1.2])<1e-12))
        case 6
            assert(max(abs(d-[0 4 24 44 -336]))<1e-10)
        case 7
            assert(isequal(ok,logical([1 1 0])) && isnan(raw(3)) && abs(alt(3)+2)<1e-13 && abs(raw(2)+2)<3e-6)
        case 8
            assert(all(abs(u./xt+v./yt-1)<1e-13) && all(abs(u./xn+v./yn-1)<1e-13) && all(abs((yt./xt).*(yn./xn)+1)<1e-13))
        case 9
            assert(max(abs(p(2:3)-4*cos(4)))<6e-6 && max(abs(q(2:3)-sin(4)))<1e-6)
        case 10
            assert(max(abs(deg-[28.072486935853 71.565051177078 71.565051177078 90]))<1e-9)
        case 11
            assert(y^2==4*p*x && norm(r-[1 0])<1e-14 && abs(dot(r+d,n))<1e-14 && abs(dot(r-d,[y 2*p]))<1e-14)
    end
end
