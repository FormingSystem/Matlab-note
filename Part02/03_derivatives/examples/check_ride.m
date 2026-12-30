function [blocks,outputs,logText] = check_ride()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '原点的高度是 0，左边上升，右边下降。两段相遇，切线方向不同。'
        '按平方项、一次项和常数项读第二行。第三行核对起点和终点的斜率。'
        '终点高度减起点高度为负。右直线在横坐标 30 处也应给出同一高度。'
        '每两行是一处接头。高度和斜率对得上，最后一列却有跳变。'
        '同一字母的两行接着读。计算用原系数，屏幕上的小数只供查看。'
        '前三列量出位置、高度和斜率。第四列是二阶导数，末列表示三项都通过。'
        '两次都满足参与求解的十一行。单独检查出口高度，第二次低了约 1.14 米。'
        '前两列相同。最后一列从正二跳到负二，不能由分段的等号决定。'
        '抬高出口后两段斜率相同。曲线末端比新右直线低 1 米，接头断开。'
        '新出口高度是负六米，比原来高六米。用两端斜率的平均值独立复核。'
    };
    expected = {
        '-1 -0.8 0 0.0 1 -1.6 slopes 0.8 -1.6'
        'rank 3 f -0.04 0.80 0.00 slope 0.8 -1.6'
        'change -12.0 m right -1.6 36.0 at 30: -12.0 -12.0'
        'y slope d2 0.0 0.8 0.00 0.0 0.8 -0.08 -12.0 -1.6 -0.08 -12.0 -1.6 0.00'
        'size 11 11 rank 11 g -0.0049383 0.0000000 g 0.8000000 0.0000000 q -0.044444 0.933333 -0.133333 h 0.0049383 -0.4444444 h 11.7333333 -97.3333333'
        '0 0.000 0.800 0.000 1 3 2.267 0.667 -0.089 1 27 -7.333 -1.467 -0.089 1 30 -12.000 -1.600 0.000 1'
        'b=27 rank=11 pass=1 end -12.000000 m gap 0.000000 m b=25 rank=11 pass=1 end -13.138462 m gap -1.138462 m'
        '0 0 2 0 0 -2'
        'rank 11 gap -1.00 m slope -1.60 -1.60'
        'slope 0.6 -1.0 end -6.00 ref -6.00 shift 6.00 m'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'ride.m'),notes,expected, ...
        '第二篇第 3 章　设计过山车',nargout~=1,here);
    if nargout ~= 1
        verifyJoints()
        fprintf('RIDE_OK sections=%d\n',numel(blocks))
    end
end

function verifyJoints()
    % 用独立分数解定标。四个接头均在左右两段上求值，单列未进入求解的高度。
    ref = [-2/405 0 4/5 0 -2/45 14/15 -2/15 2/405 -4/9 176/15 -292/3];
    target = [0 4/5 0;34/15 2/3 -4/45;-22/3 -22/15 -4/45;-12 -8/5 0];
    for b = [27 25]
        [A,d] = ride_system(3,b);
        assert(isequal(size(A),[11 11]) && rank(A)==11)
        z = A\d;
        if b==27, assert(norm(z-ref.',inf)<1e-10), end
        p = [0 0 0.8 0;z(1:4).';0 z(5:7).';z(8:11).';0 0 -1.6 36];
        x = [0 3 b 30];
        for j = 1:4
            vals = zeros(2,3);
            for side = 1:2
                c = p(j+side-1,:);
                for k = 1:3
                    vals(side,k) = polyval(c,x(j));
                    c = polyder(c);
                end
            end
            if b==27
                assert(all(abs(vals-target(j,:)) < [1e-9 1e-10 1e-11],'all'))
            end
            mismatch = vals(1,:)-vals(2,:);
            want = [-74/65*(b==25 && j==4),0,0];
            assert(all(abs(mismatch-want)<[1e-9 1e-10 1e-11]))
        end
        if b==27
            assert(abs(polyval(p(3,:),10.5)-143/30)<1e-10)
            assert(abs(polyval(polyder(p(3,:)),10.5))<1e-10)
            assert(abs(polyval(p(4,:),30)-(-11)+1)<1e-9)
            d([2 10]) = [0.6;-1];
            w = A\d;
            assert(abs(polyval(w(8:11),30)+6)<1e-9)
        end
    end
    for bad = [0 3 5 3;27 3 4 30]
        rejected = false;
        try
            ride_system(bad(1),bad(2));
        catch err
            rejected = startsWith(err.identifier,'MATLAB:');
        end
        assert(rejected)
    end
end
