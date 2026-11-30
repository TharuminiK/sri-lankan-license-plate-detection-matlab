clc;
clear;
close all;

%% Read Image

imageFolder = 'Dataset - Copy';
imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

imageNumber = 9;      % Change image number

img = imread(fullfile(imageFolder,imageFiles(imageNumber).name));

%% Original

figure
imshow(img)
title('Original Image')

%% Grayscale

gray = rgb2gray(img);

%% Pipeline A : Blackhat only

blackhatOnly = imbothat(gray,...
    strel('rectangle',[15 15]));

%% Pipeline B : CLAHE + Blackhat

grayCLAHE = adapthisteq(gray);

blackhatCLAHE = imbothat(grayCLAHE,...
    strel('rectangle',[15 15]));

%% Display Comparison

figure

subplot(2,2,1)
imshow(gray)
title('Original Gray')

subplot(2,2,2)
imshow(grayCLAHE)
title('CLAHE')

subplot(2,2,3)
imshow(blackhatOnly,[])
title('Blackhat Only')

subplot(2,2,4)
imshow(blackhatCLAHE,[])
title('CLAHE + Blackhat')

figure

subplot(1,2,1)
imhist(blackhatOnly)
title('Histogram - Blackhat Only')

subplot(1,2,2)
imhist(blackhatCLAHE)
title('Histogram - CLAHE + Blackhat')

%%%%%%%%%%% CHOOSED BLACKHAT AFTER THE COMPARISON %%%%%%%%%%%%