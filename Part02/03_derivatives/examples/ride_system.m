function [A,d] = ride_system(a,b)
% 入口在原点，出口横坐标为 30 m。右直线的高度留作核对。
% SPDX-License-Identifier: Apache-2.0
validateattributes(a,{'double'},{'real','scalar','>',0,'<',30})
validateattributes(b,{'double'},{'real','scalar','>',a,'<',30})
C = @(x) [x^3 x^2 x 1; 3*x^2 2*x 1 0; 6*x 2 0 0];
P = C(0);
U = C(a);
V = C(b);
Q = C(30);
A = [P           zeros(3,7)
     U          -U(:,2:4)  zeros(3,4)
     zeros(3,4)  V(:,2:4) -V
     zeros(2,7)  Q(2:3,:)];
d = [0; 0.8; 0; zeros(6,1); -1.6; 0];
end
