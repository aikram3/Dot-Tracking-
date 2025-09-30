function [r1, r2, g1, g2] = find_red_and_green_dots(filename,dot_diameter)
% Automatically tracks the location of two red and green circles in a video.
% filename is the location of the video file.
% dot_diameter is a nominal value for the size of the tracking dots in pixels.
% outputs are n_frames by 2 arrays containing x and y pixel coordinates.



vidObj = VideoReader(filename);

n_frames = vidObj.NumFrames;
vidHeight = vidObj.Height;
vidWidth = vidObj.Width;

radmin = round(2/3*dot_diameter/2); % pixels
radmax = round(4/3*dot_diameter/2);

r1 = NaN(n_frames,2);
r2 = NaN(n_frames,2);
g1 = NaN(n_frames,2);
g2 = NaN(n_frames,2);

figure;
for frame = 1:n_frames
    fprintf('processing frame %d of %d\n',frame, n_frames);
    im = im2double(read(vidObj,frame));
    rch = squeeze(im(:,:,1)); % red channel
    gch = squeeze(im(:,:,2)); % green channel
    bch = squeeze(im(:,:,3)); % blue channel
    imint = sqrt(rch.^2 + gch.^2 + bch.^2); % intensity
    
    if frame == 1 % determine threshold values
        r_thresh = multithresh(rch./imint,2);
        g_thresh = multithresh(gch./imint,2);
    end
    rmask = (rch./imint) >= r_thresh(2); % binary image highlighting red dots
    gmask = (gch./imint) >= g_thresh(2); % binary image highlighting green dots
    
    [r_c, r_rad] = imfindcircles(rmask,[radmin radmax],'ObjectPolarity','bright'); %,'sensitivity',findTolerance);
    [g_c, g_rad] = imfindcircles(gmask,[radmin radmax],'ObjectPolarity','bright'); %,'sensitivity',findTolerance);

    % plotting the circles
    ang = linspace(0,2*pi,10);
    hold off;
    imagesc(2*rmask + gmask);
    hold on;
    for m = 1:length(r_rad)
        plot(r_c(m,1)+r_rad(m)*cos(ang),r_c(m,2)+r_rad(m)*sin(ang),'r');
    end
    for m = 1:length(g_rad)
        plot(g_c(m,1)+g_rad(m)*cos(ang),g_c(m,2)+g_rad(m)*sin(ang),'g');
    end
    daspect([1 1 1]);
    drawnow;

%     r_regions = regionprops(rmask); % alternative (noisier) tracking method
%     g_regions = regionprops(gmask);
%     r_c = cat(1,r_regions.Centroid);
%     r_a = cat(1,r_regions.Area);
%     g_c = cat(1,g_regions.Centroid);
%     g_a = cat(1,g_regions.Area);
    
    % keep the two largest regions, assuming those are the tracking dots
    [~,inds]=sort(r_rad,'descend');
    if length(inds) >= 2
        if r_c(inds(1),1) < r_c(inds(2),1)
            r1(frame,:) = r_c(inds(1),:);
            r2(frame,:) = r_c(inds(2),:);
        else
            r1(frame,:) = r_c(inds(2),:);
            r2(frame,:) = r_c(inds(1),:);
        end        
    end
    [~,inds]=sort(g_rad,'descend');
    if length(inds) >= 2
        if g_c(inds(1),1) < g_c(inds(2),1)
            g1(frame,:) = g_c(inds(1),:);
            g2(frame,:) = g_c(inds(2),:);
        else
            g1(frame,:) = g_c(inds(2),:);
            g2(frame,:) = g_c(inds(1),:);
        end        
    end
    
end

end