function check_limits205(folder)
% 核对 2.5 的数值清单、函数图和两份日志。可选一个新的导出目录。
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
    [blocks,~,logText] = check_continuous205();
    matchLog(assets,'continuous205',logText)
    assert(numel(blocks)==47)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_continuous205,@continuous205_lab,'continuous205',numericDir)
    matchLog(assets,'graph205',check_graph205(graphDir))
    disp('LIMITS205_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(source205,section205)
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = 0; y = 0;
    % 清单中的 flag 和 j 分别与配色函数和虚数单位同名。
    flag = 0; j = 0;
    evalc(source205);
    switch section205
        case 1  % 只换中心值
            assert(isequal(find(k),[2 4]) && u(3)==6 && v(3)==3 && isequal(v,2*x-1))
        case 2  % 中心未被采到
            assert(~any(k) && numel(y)==4 && all(y==2*x-1))
        case 3  % 先乘掩码还是先选位置
            assert(isequal(y,[1 2 3 2]) && isequal(isnan(bad),~k))
        case 4  % 极点上另给有限值
            assert(isinf(q(3)) && isequal(y,[4 64 2 64 4]))
        case 5  % 负整数两边的台阶
            assert(isequal(p,[-2 -1 -1 -1 0 0]) && isequal(q,[-1 -1 0 0 0 0]))
        case 6  % 只在闭区间内开方
            assert(isequal(find(k),2:5) && isequal(y(k),[0 sqrt(3) 2 0]) && all(isnan(y(~k))))
        case 7  % 保留原分母再除
            assert(isequal(y(k),[.75 1.5 6]) && isnan(y(4)))
        case 8  % 接点归右支
            assert(isequal(a,[2.5 4 3.75]) && isequal(b,[2.5 3 2.75]))
        case 9  % 从角度本身识别禁点
            assert(all(isfinite(q)) && isequal(find(k),[1 5]) && max(abs(y(~k)-[-1 0 1 -1]))<1e-14)
        case 10  % 对数与分母的共同限制
            assert(isequal(find(k),[3 5]) && abs(y(3)+pi/4)<1e-14 && isreal(y))
        case 11  % 内层的极限与取值
            assert(isnan(y(2)) && abs(z(2)-pi/6)<1e-14 && isequal(y([1 3]),z([1 3])))
        case 12  % 跨过外层的实数边界
            assert(nnz(k)==1 && y(2)==0 && all(isnan(y(~k))))
        case 13  % 内层跳跃而平方相接
            assert(isequal(u,[-1 -1 1 1 1]) && all(y==1))
        case 14  % 两条带边是否确有交点
            assert(all(u>0 & v<0) && abs(u(1)-.643)<1e-12 && abs(v(2)+.103)<1e-12)
        case 15  % 同样变号却没有零点
            assert(~any(u==0) && ~any(v==0) && isnan(v(3)) && x(3)==0)
        case 16  % 每一轮只保留一半
            assert(a==1.40625 && b==1.4375 && g(a)<0 && g(b)>0)
        case 17  % 解方程后回到电压
            assert(flag==1 && r>1.4142 && r<1.4143 && e==u-3 && abs(e)<1e-13)
        case 18  % 区间和小数舍入
            assert(isequal(sign(g),[-1 1 -1 1]) && isequal(round(1000*t),[1414 1415 1414 1414]))
        case 19  % 小残差也能离根很远
            assert(h(1)==h(2) && e(2)<1e-9 && h(2)>.7)
        case 20  % 整点采样会漏掉改值
            assert(isequal(k,logical([1 1 1 1 0])) && u(5)==5 && v(5)==8)
        case 21  % 重复采到分界点
            assert(isequal(find(u~=v),[2 5]) && isequal(v,[1 3 3 5 3 3]))
        case 22  % 采样率切换时刻
            assert(isequal(s,[1 4 1 4 4 1 1]) && nnz(k)==3 && ~any(a & b))
        case 23  % 分子与分母各自为零
            assert(isequaln(y,[NaN 0 -0.5 0]) && isequal(k,logical([0 1 1 1])))
        case 24  % 立方根的实数取法
            assert(abs(v(2)+2)<1e-14 && isreal(v) && max(abs(w-u))<1e-12)
        case 25  % 闭端点从哪一侧靠近
            assert(isequaln(y,[NaN 2 1.890625 1.8125 1.75]) && isreal(y))
        case 26  % 开区间与算式的许可范围
            assert(isequaln(y,[-11 -25 -53 NaN NaN]) && k(5) && ~m(5) && ~k(4))
        case 27  % 分段定义优先于约分式
            assert(isnan(u(2)) && v(2)==.75 && y(2)==2 && all(u([1 3])==y([1 3])))
        case 28  % 区分两个分母零点
            assert(isequaln(z,[NaN 1 1/9 .1 1/11]) && isnan(y(4)) && nnz(k)==3)
        case 29  % 原商与补点值逐项对照
            assert(isequal(find(isnan(y)),[1 4]) && isequal(z,[-9 -10 -8 -9]) && isequal(r,z))
        case 30  % 用原分母检查约分结果
            assert(isequal(find(k),[2 4]) && y(1)==-Inf && z(1)==Inf && isnan(y(3)) && z(3)==.2 && isequal(y(k),[1 1/6]))
        case 31  % 只筛掉平方根不允许的输入
            assert(isequal(v,[-1 7 8]) && isnan(y(1)) && max(abs(y(k)-[-2 sqrt(8) 4]))<1e-13)
        case 32  % 区分函数定义域和浮点范围
            assert(y(1)==log(4) && isinf(s(2)) && v(2)==0 && isnan(y(2)))
        case 33  % 分两次筛选根号里的商
            assert(isequal(find(~k),2) && isequal(find(k & ~m),[3 4]) && isequal(find(m),[1 5 6]) && max(abs(y(m)-[sqrt(3) 0 sqrt(.2)]))<1e-13)
        case 34  % 从指数值反查横坐标
            assert(max(abs(exp(t)-b))<1e-13 && max(abs(y-[pi pi/2 0]))<1e-13)
        case 35  % 追踪对数的实际输入
            assert(isequal(u,[46/5 4 50/21]) && abs(y(2)-2*log(2))<1e-13)
        case 36  % 相减前保留两边的计算结果
            assert(abs(u-.5)<eps && abs(v-.5)<eps && abs(u-v)<2*eps)
        case 37  % 同一切换电压下的两档限流值
            assert(isequal(find(k),[3 4]) && isequal(v,[0 4.98 5 5]) && isequal(w,[0 4.98 4.8 4.8]))
        case 38  % 由两处接合条件求参数
            assert(isequal(p,[3;-2]) && y(1)==x(1)+2 && y(2)==10-(x(2)-4)^2)
        case 39  % 最终数值相同仍要查输入
            assert(isequal(x(k),[-2 0 1]) && isinf(u(2)) && v(2)==0 && isequal(v,y) && isequal(y(k),[1 1 4]))
        case 40  % 补一个点还要保留另一个禁点
            assert(y(1)==-Inf && z(1)==Inf && isnan(y(3)) && z(3)==4/3 && all(y([2 4])==z([2 4])))
        case 41  % 开区间内还有一个根吗
            assert(y(1)==0 && abs(y(2)-(0.5-pi/8))<1e-14 && y(2)>0 && y(3)<0)
        case 42  % 从百分位网格中选出相邻两点
            assert(isequal(j,[29 30]) && y(29)<0 && y(30)>0 && isequal(x(j),[1.28 1.29]))
        case 43  % 先定位再检查百分位
            assert(isequal(sign(y),[-1 -1 1 1]) && all(abs(y-(log(x)./log(2)+2*x-4))<1e-14))
        case 44  % 从舍入分界向右找根
            assert(y(1)<0 && y(2)>0 && r>1.0105001 && r<1.0105003 && abs(f(r))<1e-13)
        case 45  % 先筛掉中心再取倒数
            assert(all(ok) && y(3)==0 && y(5)<0 && y(4)<0 && max(abs(y+fliplr(y)))<1e-14)
        case 46  % 去分母后回到原方程
            assert(isequal(k,[false true true true false]) && all(isnan(z([1 5]))) && z(2)>0 && z(4)<0 && abs(z(3))<1e-14 && abs(y(3))<1e-14)
        case 47  % 两次行程在同一相对时刻的位置
            assert(isequal(d,[-120 -88 -12 67 120]) && abs(s-340/79)<1e-14 && abs(p-(b(3)+w*(b(4)-b(3))))<1e-12)
    end
end
