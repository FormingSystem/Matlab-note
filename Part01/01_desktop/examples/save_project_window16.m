function save_project_window16(fig,file)
% 导出整幅工程记录图，核对标题栏两端与宽高比。
% SPDX-License-Identifier: Apache-2.0
    cleanup = onCleanup(@() delete(fig));
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [h,w,~] = size(rgb);
        assert(w>=1920 && h>=1080 && abs(9*w-16*h)<=9,'请检查屏幕缩放比例。')
        edge = double(rgb(round(.06*h),round([.01 .99]*w),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        % 分数缩放时仅复制外沿补足 16:9，再将完整窗口等比缩小。
        if w~=1920 || h~=1080
            n = ceil(max(w/16,h/9));
            x = (1:16*n)-floor((16*n-w)/2);
            y = (1:9*n)-floor((9*n-h)/2);
            rgb = rgb(max(1,min(h,y)),max(1,min(w,x)),:);
            imwrite(imresize(rgb,[1080 1920]),file)
        end
        return
    end
    error('标题栏未完整导出。')
end
