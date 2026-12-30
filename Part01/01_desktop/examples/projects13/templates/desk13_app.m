function volts = desk13_app(raw)
    mv = desk13_sensor(raw);
    volts = mv / 1000;
end
% SPDX-License-Identifier: Apache-2.0
