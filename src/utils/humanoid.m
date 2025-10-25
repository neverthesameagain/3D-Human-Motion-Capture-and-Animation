% humanoid.m
% Automatically animates a humanoid from per-joint angle data in joint_angles.mat

clc; clear all; close all;

%% 1) Load and normalize data
fileName = 'joint_angles.mat';
if ~isfile(fileName)
    error('Could not find %s in %s.', fileName, pwd);
end

S = load(fileName);
if ~isfield(S, 'jointAngles')
    error('MAT‑file "%s" does not contain a variable ''jointAngles''.', fileName);
end
jointAngles = S.jointAngles;

% Transpose any [3 x N] to [N x 3]
jointNames = fieldnames(jointAngles);
for i = 1:numel(jointNames)
    data = jointAngles.(jointNames{i});
    [r,c] = size(data);
    if r <= 3 && c > 3
        jointAngles.(jointNames{i}) = data.';
    end
end

% Determine frame count and channels
firstData = jointAngles.(jointNames{1});
[numFrames, nCh] = size(firstData);
if nCh < 3
    error('Expected ≥3 columns per joint, but got %d.', nCh);
end
fprintf('Loaded %d joints, %d frames, %d channels/joint\n', numel(jointNames), numFrames, nCh);

%% 2) Set up globals for animation
global jointAngles orientation current_position;
orientation = 0;
current_position = [0; 0; 0];

%% 3) Figure setup
fig = figure('Name','Humanoid Animation','NumberTitle','off');
hold on; axis equal; grid on;
xlabel('X'); ylabel('Y'); zlabel('Z'); view(3);

title('Humanoid Animation (Automatic)');

%% 4) Automatic animation loop
f = 1;
while ishandle(fig)
    updateHumanoid(f);
    f = f + 1;
    if f > numFrames, f = 1; end
    pause(1/30);  % ~30 FPS
    drawnow;
end

%% --- Local functions ---

function updateHumanoid(frame)
    global jointAngles current_position orientation;
    cla;
    % Extract hip angles
    hipAng = jointAngles.Hips(frame,:) * pi/180;
    R0    = rot_z(orientation) * rot_z(hipAng(3)) * rot_y(hipAng(2)) * rot_x(hipAng(1));
    p0    = current_position;

    % Body dims
    d_sh = 0.5; d_hi = 0.4; d_to = 0.7;
    pL_sh1 = [0;  d_sh/2;   0];  pR_sh1 = [0; -d_sh/2;   0];
    pL_hi1 = [0;  d_hi/2; -d_to]; pR_hi1 = [0; -d_hi/2; -d_to];

    % Transform
    pL_sh = R0*pL_sh1 + p0;  pR_sh = R0*pR_sh1 + p0;
    pL_hi = R0*pL_hi1 + p0;  pR_hi = R0*pR_hi1 + p0;

    % Head
    nB = [0;0;0.1]; nT = [0;0;0.25];
    pNB = R0*nB + p0; pNT = R0*nT + p0;
    headAng = jointAngles.Head(frame,:)*pi/180;
    R_h = rot_z(headAng(3))*rot_y(headAng(2))*rot_x(headAng(1));
    [X,Y,Z] = sphere(20);
    rad = 0.2;
    surf(rad*X+pNT(1), rad*Y+pNT(2), rad*Z+pNT(3), 'FaceColor',[0.8 0.8 0.8],'EdgeColor','none');
    hold on;

    % Draw limbs
    drawLimb('LeftUpLeg',   pL_hi, frame, R0);
    drawLimb('RightUpLeg',  pR_hi, frame, R0);
    drawLimb('LeftArm',     pL_sh, frame, R0);
    drawLimb('RightArm',    pR_sh, frame, R0);

    % Hip center point
    plot3(p0(1),p0(2),p0(3), 'k.', 'MarkerSize',15);
end

function drawLimb(name, pStart, frame, Rbase)
    global jointAngles;
    ang = jointAngles.(name)(frame,:) * pi/180;
    R1  = rot_z(ang(3))*rot_y(ang(2))*rot_x(ang(1));
    len = 0.5;
    pE  = Rbase*(R1*[len;0;0]) + pStart;
    line([pStart(1),pE(1)], [pStart(2),pE(2)], [pStart(3),pE(3)], 'LineWidth',3,'Color','b');
end

function R = rot_x(t)
    R = [1 0 0; 0 cos(t) -sin(t); 0 sin(t) cos(t)];
end
function R = rot_y(t)
    R = [cos(t) 0 sin(t); 0 1 0; -sin(t) 0 cos(t)];
end
function R = rot_z(t)
    R = [cos(t) -sin(t) 0; sin(t) cos(t) 0; 0 0 1];
end
