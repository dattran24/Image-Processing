%% Load the image
clc; 
X=double(imread('cameraman.pgm'));
X=X/255;
h = imshow(X,[]);
v = getimage(h);
str=sprintf('img-qq.jpg');
imwrite(v,str);

%% Create the Gaussian kernel with a size of 9x9 and a center of 4
[P,center]=psfGauss([9,9],4);

%% Perform the convolution to get the blurred and noisy image
B=imfilter(X,P,"symmetric");
randn('seed',314);
Bobs=B+1e-3*randn(size(B));
subplot(1,2,1);
imshow(X,[]);
subplot(1,2,2);

%% Save the blurred image
h = imshow(Bobs,[]);
v = getimage(h);
str=sprintf('img-blurred.jpg');
imwrite(v,str);

%% Setting parameters
wav=@(X)X;
iwav=@(X)X;
pars=[];
MAXITER=200;
pars.MAXITER=2*MAXITER;
gamma=1e-4;

%% Find approximate optimal solution by ALM-1.5
[X_GIALM11,GIALM11fun_all,GIALM11time_all,totalsub_allGIALM11]=GIALM(Bobs,P,center,wav,iwav,gamma,pars,1.1);
fval=GIALM11fun_all(end);
h = imshow(X_GIALM11,[]);
v = getimage(h);
str=sprintf('img-deblurred-GIALM-11-256-%d.jpg',length(GIALM11fun_all));
imwrite(v,str);
pars.fval=fval;
pars.time=15;


%% Running algorithms 
pars.MAXITER=MAXITER;
[X_ALM15,ALM15fun_all,ALM15time_all,totalsub_allALM15]=ALM(Bobs,P,center,wav,iwav,gamma,pars,1.5);
%% Save the deblurred image
h = imshow(X_ALM15,[]);
v = getimage(h);
str=sprintf('img-deblurred-IALM-15-30s-%d.jpg',length(ALM15fun_all));
imwrite(v,str);

[X_GIALM11,GIALM11fun_all,GIALM11time_all,totalsub_allGIALM11]=GIALM(Bobs,P,center,wav,iwav,gamma,pars,1.1);
%% Save the deblurred image
h = imshow(X_GIALM11,[]);
v = getimage(h);
str=sprintf('img-deblurred-GIALM-11-30s-%d.jpg',length(GIALM11fun_all));
imwrite(v,str);
[X_GIALM3,GIALM3fun_all,GIALM3time_all,totalsub_allGIALM3]=GIALM(Bobs,P,center,wav,iwav,gamma,pars,3);
h = imshow(X_GIALM3,[]);
v = getimage(h);
str=sprintf('img-deblurred-GIALM-3-30s-%d.jpg',length(GIALM3fun_all));
imwrite(v,str);
[X_ALM2,ALM2fun_all,ALM2time_all,totalsub_allALM2]=ALM(Bobs,P,center,wav,iwav,gamma,pars,2);
h = imshow(X_ALM2,[]);
v = getimage(h);
str=sprintf('img-deblurred-IALM-2-30s-%d.jpg',length(ALM2fun_all));
imwrite(v,str);