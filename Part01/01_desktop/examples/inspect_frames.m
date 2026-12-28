% 每行依次为时刻（秒）和两路仪器码。−1 表示该路故障。
% SPDX-License-Identifier: Apache-2.0
frames = [0 6 2; 2 -1 5; 3 8 4];
dims = size(frames)
count = size(frames,1)
fields = size(frames,2)
tail = frames(end,:)
