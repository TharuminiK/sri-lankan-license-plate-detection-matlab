clc;
clear;
close all;

%% Read Image

imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

imageNumber = 9;

img = imread(fullfile(imageFolder,imageFiles(imageNumber).name));

%% Original

figure
imshow(img)
title('Original Image')

%% Grayscale

gray = rgb2gray(img);

%% Enhancement Methods

% Original grayscale
grayOriginal = gray;

% CLAHE
grayCLAHE = adapthisteq(gray);

% Histogram Equalization
grayHistEq = histeq(gray);

% Gaussian Filter
grayGaussian = imgaussfilt(gray,2);

% Median Filter
grayMedian = medfilt2(gray,[3 3]);

% Top-hat
topHat = imtophat(gray,...
    strel('rectangle',[15 15]));

% Blackhat
blackHat = imbothat(gray,...
    strel('rectangle',[15 15]));

%% Display Comparison

figure

subplot(3,3,1)
imshow(grayOriginal)
title('Original Gray')

subplot(3,3,2)
imshow(grayCLAHE)
title('CLAHE')

subplot(3,3,3)
imshow(grayHistEq)
title('Histogram Equalization')

subplot(3,3,4)
imshow(grayGaussian)
title('Gaussian Filter')

subplot(3,3,5)
imshow(grayMedian)
title('Median Filter')

subplot(3,3,6)
imshow(topHat,[])
title('Top-hat')

subplot(3,3,7)
imshow(blackHat,[])
title('Blackhat')


%%%%%%%%%%%%%%%%% GOT AN IDEA ABOUT THE FILTERS %%%%%%%%%%%%%%%%%%%%%