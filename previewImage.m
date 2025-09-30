function [filename] = previewImage()
% Automatically gives path to the video.
% outputs path and first frame display.

[filename pathname] = uigetfile('*.*','Choose a video file');

filename = [pathname filename];

vidObj = VideoReader(filename);

vidFrame = read(vidObj,1);
    
imshow(vidFrame);