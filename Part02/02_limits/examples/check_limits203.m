function check_limits203(folder)
% 核对 2.3 的数值清单、函数图和两份日志。可选一个新的导出目录。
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
    [blocks,~,logText] = check_laws203();
    matchLog(assets,'laws203',logText)
    assert(numel(blocks)==41)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_laws203,@laws203_lab,'laws203',numericDir)
    matchLog(assets,'graph203',check_graph203(graphDir))
    disp('LIMITS203_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(source203,section203)
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = 0; y = 0;
    evalc(source203);
    switch section203
        case 1  % 分开看分子和分母
            assert(isequaln(u./v,[2/7 NaN 2/9]))
        case 2  % 同一横坐标上合并运算
            assert(s(2)==-3 && p(5)==-6 && abs(p(6)+2.9799)<1e-12)
        case 3  % 换掉一个因子
            assert(all(abs(q(2+h)-[41 401])<1e-9) && abs(R(2)+.0099)<1e-12)
        case 4  % 奇次实根与分数幂
            assert(isequal(u,[-2 0 2]) && abs(imag(v(1))-sqrt(3))<1e-12)
        case 5  % 先验分母再除
            assert(isequal(p,[15 10]) && isequal(ok,[true false]) && isequal(v,3))
        case 6  % 原式与延拓式
            assert(isequaln(f,[NaN 2/7 NaN 2/9]) && isequaln(g,[NaN 2/7 .25 2/9]))
        case 7  % 同是零比零的三种方向
            assert(all(abs(a-h)<1e-15) && all(b==1) && all(abs(c.*h-1)<1e-14))
        case 8  % 展开前后比较增量
            assert(all(d(4:5)==0) && all(p(4:5)==0) && all(q(4:5)==4))
        case 9  % 共轭式保留了哪一项
            assert(p(4)==0 && q(4)==.25 && isnan(p(5)) && q(5)==.25)
        case 10  % 两个根式差与倒数差
            assert(isnan(p(4)) && q(4)==2/3 && r(4)==-1/9)
        case 11  % 从左右两边拆绝对值
            assert(isequaln(q,[-1 -1 NaN 1 1]))
        case 12  % 只在对应分支求值
            assert(isnan(y(3)) && isreal(y) && abs(y(2)-.02)<1e-12 && abs(y(4)-.1)<1e-12)
        case 13  % 配出分界点两侧的同一高度
            assert(isequal(R,[1 2 3]) && c(R==L)==3)
        case 14  % 在负整数附近取整
            assert(isequal(floor(x),[-3 -2 -2 -1 0 1 2]) && fix(-.2)==0)
        case 15  % 从下方靠近整数
            assert(a(2)<1 && a(3)==1 && isequal(y,[0 0 1 1 1 0]))
        case 16  % 三角零点的符号
            assert(isequal(a,[1 1 -1 -1]) && isequal(b,[1 0 -1 0]))
        case 17  % 夹住振荡的读数
            assert(all(ok) && abs(y(1)-.04*sin(-10))<1e-12)
        case 18  % 固定误差与输入距离
            assert(isequal(b1<.01,[false false false false true]) && all(b2(3:5)<.01))
        case 19  % 分母能否变号
            assert(all(p<0) && isequal(sign(q),[1 1 -1 -1]))
            assert(max(abs(p-[-300 -30000 -30000 -300]))<1e-8)
        case 20  % 核对实立方根
            assert(isreal(y) && abs(y(2)+12)<1e-12)
            assert(max(abs(p.^3-(2*x-2)))<1e-12)
        case 21  % 检查被消掉的因子
            assert(isequal(ok,logical([1 0 1])) && isnan(u(2)))
            assert(isequal(u(ok),[5.5 6.5]) && isequal(v,[5.5 6 6.5]))
        case 22  % 固定公式改变基点
            assert(isnan(p(2)) && q(2)==2/7)
            assert(isinf(p(5)) && isinf(q(5)) && p(4)<0 && p(6)>0)
            assert(max(abs(p([1 3 4 6])-q([1 3 4 6])))<1e-8)
        case 23  % 同一个根式的两种算法
            assert(s(3)==4 && u(3)==0 && v(3)==1/8)
            assert(abs(u(1)-v(1))<1e-12 && v(1)<1/8)
        case 24  % 从大数的差追查结果
            assert(max(abs(y-2./(2*t+1)))<1e-9)
            assert(all(y(1:2)>2) && all(y(3:4)<2))
        case 25  % 只通分是否足够
            assert(s(3)==1 && a(3)==0 && b(3)==0 && c(3)==-1.5)
            assert(abs(a(1)-c(1))<1e-10 && abs(b(1)-c(1))<1e-10)
        case 26  % 同一组增量换基点
            assert(a==2 && max(abs(u-v))<1e-10 && all(u<0))
            assert(all((f(-2+h)-f(-2))./h>0))
        case 27  % 在图的空白处补算
            assert(all(L<0.8 & R>0.8) && all(diff(R-L)<0))
            assert(max(abs(L-(sqrt(4-5*h)+2)/5))<1e-10)
            assert(max(abs(R-(sqrt(4+5*h)+2)/5))<1e-10)
        case 28  % 数表再估四位小数
            assert(all(L>1/sqrt(5) & R<1/sqrt(5)))
            assert(all(round([L(4) R(4)],4)==0.4472))
        case 29  % 指数因子的峰与谷
            assert(max(abs(b-exp([2 -2 2 -2 2 -2])))<1e-12)
            assert(all(diff(y(1:2:5))<0) && all(diff(y(2:2:6))<0))
        case 30  % 拆开绝对值分母
            assert(all(d<0 & u<0) && max(abs(y+1./x.^2))<1e-12)
        case 31  % 倒数作差前保留符号
            assert(all(u==-v) && max(abs((u-v).*h-2))<1e-12)
        case 32  % 分界和右侧的倒数差
            assert(isinf(u(1)) && isinf(v(1)) && isnan(d(1)))
            assert(isequal(d(2:3),[0 0]) && isequal(u(2:3),[4 2]))
        case 33  % 换参数核对接缝
            assert(isequal(B,[3 2]) && all(R>B))
            assert(all(abs(L-3.001)<1e-12) && all(abs(R.^2-B.^2-0.002)<1e-12))
        case 34  % 负数的两种取整
            assert(isequal(a,[-5 -5 -4 -4]))
            assert(isequal(b,[-4 -4 -4 -3]))
        case 35  % 峰值附近的舍入
            assert(t(3)>1 && c(3)==1 && c(2)<1)
            assert(isequal(y,[3 2 3]))
        case 36  % 两种长度计算
            assert(u(1)==1.2 && abs(v(2)-0.96)<1e-14)
            assert(b(5)==1 && u(5)==0 && v(5)>1.69e-9 && v(5)<1.70e-9)
        case 37  % 多项式的两种写法
            assert(isequal(p,[64.375 25 8.375]) && isequal(p,q))
        case 38  % 固定参考电压
            assert(isequal(use,[true false true]) && u(2)==1.8 && v(2)==2.5)
            assert(isnan(q(2)) && all(abs(q(use)+0.4)<1e-14))
        case 39  % 两个跳变因子相乘
            assert(isequal(u,[-2 0 2]) && isequal(v,[3 0 -3]))
            assert(isequal(p,[-6 0 -6]))
        case 40  % 根式商的两条计算路径
            assert(x(3)>2 && a(3)==3 && b(3)==2 && isnan(u(3)))
            assert(abs(v(3)+4/3)<1e-14 && all(abs(u(1:2)-v(1:2))<1e-11))
        case 41  % 半径缩小时的截距
            assert(abs(v(1)-7.2)<1e-13 && all(diff(v)>0))
            assert(r(4)==Y(4) && isinf(u(4)) && u(4)>0 && v(4)==8)
            assert(all(abs(u(1:3)-v(1:3))<1e-9))
    end
end
