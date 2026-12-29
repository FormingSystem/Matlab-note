function check_limits207(folder)
% 核对 2.7 的数值清单、函数图和两份日志。可选一个新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    numericDir = '';
    graphDir = '';
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的导出目录。')
        [ok,message,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',message)
        numericDir = fullfile(folder,'numbers');
        graphDir = fullfile(folder,'graphs');
    end
    restore = limits902_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_rates207();
    matchLog(assets,'rates207',logText)
    assert(numel(blocks)==35)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_rates207,@rates207_lab,'rates207',numericDir)
    matchLog(assets,'graph207',check_graph207(graphDir))
    disp('LIMITS207_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(source207,section207)
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = 0; y = 0;
    evalc(source207);
    switch section207
        case 1  % 第三秒附近的电压
            assert(isequal(size(q),[1 6]) && all(diff(q)>0) && abs(q(3)+0.737)<0.002)
        case 2  % 从割线到切线
            assert(all(abs(q-s)<1e-12) && q(1)==3 && q(6)==5)
        case 3  % 动点和增量的两种写法
            assert(isequal(p,q) && all(abs(s-p)<1e-14) && s(1)==-1)
        case 4  % 两点重合时的差商
            assert(x(3)==3 && isnan(q(3)) && d(2)~=h(2) && s(3)==-2/3)
        case 5  % 折点两侧的割线
            assert(all(L==-1 & R==1 & S==0))
        case 6  % 从放手到落地之前
            assert(abs(s(3)-60)<1e-12 && v(1)==9.8 && w(3)<0 && b>3 && b<4)
        case 7  % 换一个求导点
            assert(isequal(f(a),[-3 -4 -3]) && isequal(m,[-2 0 2]) && all(q-m==h))
        case 8  % 减错基点高度
            assert(all(w-q==1./h) && w(2)<0 && w(3)>0)
        case 9  % 根式相减前后
            assert(d(1)<0 && d(2)>0 && q(1)<-1/16 && q(2)>-1/16)
            assert(all(abs(q(1:2)-r(1:2))<2e-12))
            assert(d(3)==0 && isnan(q(3)) && r(3)==-1/16)
        case 10  % 差商离极限有多远
            assert(all(d~=0) && e(4)>e(2) && b(4)<b(2))
        case 11  % 两条直线都经过切点
            assert(isequal(point & slope,logical([1 0 0])) && point(2) && slope(3))
        case 12  % 成本增加多少
            assert(all(abs(e-0.02*h.^2)<1e-12) && abs(q(2)-6.02)<1e-12)
        case 13  % 固定第三秒查全表
            assert(isequaln(q,[-75 -62 NaN -46 -41]) && h(3)==0)
        case 14  % 相邻区间与中心估计
            assert(isequal(q,[-88 -62 -46 -36]) && p==-54 && s==p)
        case 15  % 左右时距不相等
            assert(isequal(q,[-62 -41]) && p==-51.5 && s==-48 && w==s)
        case 16  % 步长和电压分辨率
            assert(abs(q(5)+0.73576)<1e-5 && s(5)==0 && p(5)==0)
        case 17  % 同一个基点的四条割线
            assert(isequaln(m,[1 1.75 NaN 2.25 3]) && f(a)==-2)
        case 18  % 直线在另一个位置也过曲线
            assert(isequal(f-l,[0 2 0 4]) && f(3)==2)
        case 19  % 到达地面的时刻
            assert(abs(b-3)<1e-14 && abs(y(end))<1e-12 && abs(v(3)+29.4)<1e-12)
        case 20  % 同一高度的两次经过
            assert(isequal(H,[0 10 18 10 0]) && isequal(v,[12 8 0 -8 -12]))
        case 21  % 共用一笔位置的四段运动
            assert(isequal(d,[0 2 2.5 6]) && isequal(v,[0 1 2.5 3]))
        case 22  % 加到基点后还剩多少
            assert(isequal(k,logical([1 1 1 1 0])) && max(abs(q(k)-s(k)))<1e-13 && isnan(q(5)) && s(5)==3/8)
        case 23  % 先查原式再查差商
            assert(isequal(m,logical([0 1 0 1])) && all(isnan(q(~m))) && isnan(s(1)) && s(3)==3/4 && max(abs(q(m)-s(m)))<1e-14)
        case 24  % 三个基点共用一个步长
            assert(isequal(m,[-8 0 2]) && isequal(q,[-7.5 .5 2.5]) && all(q-m==h))
        case 25  % 基点可用还要查动点
            assert(isequaln(v,[7/9 7 NaN 7]) && isequaln(q,[7/6 NaN NaN 7/2]))
        case 26  % 反排两列还是只反排一行
            assert(isequal([a b c],[-1.5 -1.5 1.5]) && isequal([u;v],[-1 3;5 -1]))
        case 27  % 更换原点再算速度
            assert(s(2)==2 && r(2)==-8 && isequal(a,[-2 -4]) && isequal(a,b) && v==mean(a))
        case 28  % 两种写法核对速度方向
            assert(max(abs(q-u))<1e-14 && all(q(1:2)>1.5) && all(q(3:4)<1.5) && q(1)==2)
        case 29  % 不同基点的同一差商
            assert(max(abs(p-q))<1e-12 && p(2)>0.25 && p(3)<0.25)
        case 30  % 下一块板的成本
            assert(isequal(inc,[33 4.015625]) && isequal(inc-est,d.^2/64))
        case 31  % 按区间成对取端点
            assert(isequal(rate,[-32 -28 -22 -20]) && isequal(dt,[1 .5 .5 1]))
        case 32  % 长度随时间的平均变化
            assert(isequal(s,[12 20 28 36]) && mean(s(1:2))==16)
        case 33  % 三种相位下的差商
            assert(max(abs(s(h)))<1e-11 && max(abs(s(u)-1))<1e-12 && max(abs(s(v)+1))<1e-12)
        case 34  % 检查差商的大小
            assert(isnan(s(4)) && all(abs(s(k))<=abs(h(k))) && max(abs(s(1:3)-s(7:-1:5)))<1e-12)
        case 35  % 右端时刻改变以后
            assert(isequal(s,[-62 -41]) && mean(s)==-51.5 && v==-48)
    end
end
