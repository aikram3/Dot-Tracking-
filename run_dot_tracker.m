%% MECH 685: Tracking
% Abdullah Nabi
% Script to track dot locations in experimentation.

% start by calling this function in the command window:
% vidfilename = previewImage()

% Use file-picker window to choose your video file and display first frame.
% Determine the diameter of a tracking dot by zooming in and using
% data-tips tool to measure the width of a dot in pixels.

% Replace the next line with your own video file path and uncomment
% if you don't want to run previewImage() each time:
vidfilename = '/Users/abdullahnabi/Documents/Grad/Indpendent Study/Tracking/IMG_2579.mp4';

%% Replace these parameter values with your own measurements:
green_dot_distance = 0.40; % (meters), distance between the green dots
red_dot_distance = 0.30; % (meters), distance between the red dots
dot_diameter = 70; % estimate of the dot width in pixels


%% run the tracking function to find dots in pixel coordinates
tic
[r1, r2, g1, g2] = find_red_and_green_dots(vidfilename,dot_diameter);
time_elapsed = toc;

% determine the frame rate and create a vector of timesteps
vidObj = VideoReader(vidfilename);
nFrames = vidObj.NumFrames;
fps = vidObj.FrameRate;
t = (0:nFrames-1)/fps; % vector of timesteps
clear vidObj

fprintf('Tracking complete with average %.2f s per frame\n',time_elapsed/nFrames);


%% Use a coordinate transform to estimate displacements
y1 = NaN(1,nFrames);
y2 = NaN(1,nFrames);
for f = 1:nFrames
    % calculate unit conversion from pixel to meter based on green dots
    scale = green_dot_distance/norm(g1(f,:)-g2(f,:));
    % estimate camera's rotation from green dot positions
    cam_angle = atan2(g2(f,2)-g1(f,2), g2(f,1)-g1(f,1));
    rotmat = [cos(cam_angle),-sin(cam_angle);sin(cam_angle),cos(cam_angle)];
    % scale, rotate, and subtract offsets to find red dot locations
    % relative to the stationary frame
    g2n = (g2(f,:)-g1(f,:))*rotmat*scale;
    r1n = (r1(f,:)-g1(f,:))*rotmat*scale;
    r2n = (r2(f,:)-g1(f,:))*rotmat*scale;
    x1(f) = r1n(1); % red dot on the left
    y1(f) = r1n(2);
    x2(f) = r2n(1); % red dot on the right
    y2(f) = r2n(2);
end

% estimate the center of mass vertical displacement and rotation
yc = (y1+y2)/2;
xc = (x1+x2)/2;
theta = (y1-y2)/red_dot_distance;

% for fitting purposes subtract mean to remove constant offset
yc = yc-nanmean(yc); 
xc = xc-nanmean(xc);
theta = theta-nanmean(theta);


%% Draw the plots
figure;
subplot(2,1,1);
plot(t,y1,t,y2);
xlabel('Time (s)'); ylabel('Vertical displacement of red dots (m)');
legend('Left','Right');

subplot(2,1,2);
plot(t, yc);
xlabel('Time (s)');
ylabel('Center');

figure; 
subplot(3,1,1);
plot(t, x1)
ylabel('Left');

subplot(3,1,2);
plot(t, x2);
xlabel('Time (s)');
ylabel('Right');

subplot(3,1,3);
plot(t, xc);
xlabel('Time (s)');
ylabel('Center');
