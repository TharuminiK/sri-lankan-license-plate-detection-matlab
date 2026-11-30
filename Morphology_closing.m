clc;
clear;
close all;

%% Read Image

imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

imageNumber = 8;        % Change image

img = imread(fullfile(imageFolder,imageFiles(imageNumber).name));

%% Grayscale

gray = rgb2gray(img);

%% Selected Enhancement (Blackhat)

blackhat = imbothat(gray,...
    strel('rectangle',[15 15]));

%% Threshold : Otsu

level = graythresh(blackhat);
BW = imbinarize(blackhat,level);

%% MORPHOLOGY COMPARISON
% DILATION

SE(2,5) = strel('rectangle',[2 5]);
BW_dilate = imdilate(BW,SE(2,5));

%% Closing Comparison

BW1 = imclose(BW_dilate,...
    strel('rectangle',[2 5]));

BW2 = imclose(BW_dilate,...
    strel('rectangle',[3 7]));

BW3 = imclose(BW_dilate,...
    strel('rectangle',[3 11]));

BW4 = imclose(BW_dilate,...
    strel('rectangle',[3 15]));

BW5 = imclose(BW_dilate,...
    strel('rectangle',[5 21]));

figure

subplot(2,3,1)
imshow(BW_dilate)
title('After Dilation')

subplot(2,3,2)
imshow(BW1)
title('Closing [2×5]')

subplot(2,3,3)
imshow(BW2)
title('Closing [3×7]')

subplot(2,3,4)
imshow(BW3)
title('Closing [3×11]')

subplot(2,3,5)
imshow(BW4)
title('Closing [3×15]')

subplot(2,3,6)
imshow(BW5)
title('Closing [5×21]')

%%%%%%%%%%%%%% CHOSE [2 5] %%%%%%%%%%%%%%%%