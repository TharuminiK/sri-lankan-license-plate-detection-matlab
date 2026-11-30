clc;
clear;
close all;

%% Folder containing images
imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

fprintf('\n=============================================================\n');
fprintf('          LICENSE PLATE DATASET ANALYSIS\n');
fprintf('=============================================================\n');

for imageNumber = 1:length(imageFiles)

    fprintf('\n=============================================================\n');
    fprintf('IMAGE %d : %s\n',imageNumber,imageFiles(imageNumber).name);
    fprintf('=============================================================\n');

    %% Read image
    img = imread(fullfile(imageFolder,imageFiles(imageNumber).name));

    %% Convert to grayscale
    gray = rgb2gray(img);

    %% Contrast enhancement
    gray = adapthisteq(gray);

    %% Blackhat
    se = strel('rectangle',[9 9]);
    blackhat = imbothat(gray,se);

    %% Threshold
    level = graythresh(blackhat);
    BW = imbinarize(blackhat,level);

    %% ---------- Basic Statistics ----------

    whiteRatio = 100*nnz(BW)/numel(BW);

    CC = bwconncomp(BW);

    fprintf("Image Size           : %d x %d\n",size(img,2),size(img,1));
    fprintf("Connected Components : %d\n",CC.NumObjects);
    fprintf("White Pixels         : %.2f %%\n",whiteRatio);

    %% ---------- Region Properties ----------

    stats = regionprops(BW,...
        'Area',...
        'BoundingBox',...
        'Extent',...
        'Solidity',...
        'Eccentricity',...
        'Centroid');

    if isempty(stats)

        fprintf('\nNo connected components found.\n');
        continue;

    end

    %% Areas

    areas = [stats.Area];

    fprintf('\nArea Statistics\n');
    fprintf('------------------------------\n');
    fprintf('Largest Area : %.0f\n',max(areas));
    fprintf('Smallest Area: %.0f\n',min(areas));
    fprintf('Mean Area    : %.2f\n',mean(areas));
    fprintf('Median Area  : %.2f\n',median(areas));

    %% Sort by largest area

    [~,order] = sort(areas,'descend');

    n = min(5,length(order));

    fprintf('\nTop %d Largest Components\n',n);
    fprintf('-----------------------------------------------------------------------------------------------\n');
    fprintf('%-5s %-10s %-8s %-8s %-8s %-8s %-8s %-8s %-8s %-8s\n',...
        'Rank',...
        'Area',...
        'Width',...
        'Height',...
        'Ratio',...
        'Extent',...
        'Solidity',...
        'CenterX',...
        'CenterY',...
        'Ecc');

    fprintf('-----------------------------------------------------------------------------------------------\n');

    for i = 1:n

        k = order(i);

        bb = stats(k).BoundingBox;

        width = bb(3);
        height = bb(4);

        ratio = width/height;

        centerX = stats(k).Centroid(1);
        centerY = stats(k).Centroid(2);

        fprintf('%-5d %-10.0f %-8.1f %-8.1f %-8.2f %-8.2f %-8.2f %-8.1f %-8.1f %-8.2f\n',...
            i,...
            stats(k).Area,...
            width,...
            height,...
            ratio,...
            stats(k).Extent,...
            stats(k).Solidity,...
            centerX,...
            centerY,...
            stats(k).Eccentricity);

    end

    %% Show Images

    figure('Name',['Image ',num2str(imageNumber)]);

    subplot(2,3,1)
    imshow(img)
    title('Original')

    subplot(2,3,2)
    imshow(gray)
    title('Gray')

    subplot(2,3,3)
    imshow(blackhat,[])
    title('Blackhat')

    subplot(2,3,4)
    imshow(BW)
    title('Binary')

    subplot(2,3,5)
    imshow(label2rgb(bwlabel(BW)))
    title('Connected Components')

    subplot(2,3,6)
    imshow(img)
    hold on

    for i = 1:n

        k = order(i);

        rectangle('Position',stats(k).BoundingBox,...
            'EdgeColor','r',...
            'LineWidth',2);

        text(stats(k).Centroid(1),...
             stats(k).Centroid(2),...
             num2str(i),...
             'Color','y',...
             'FontWeight','bold',...
             'FontSize',12);

    end

    title('Top 5 Largest Blobs')

end

fprintf('\n=============================================================\n');
fprintf('DATASET ANALYSIS FINISHED\n');
fprintf('=============================================================\n');