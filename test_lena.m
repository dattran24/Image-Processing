%% Load the image
clc; 
X=double(imread('lena_gray.bmp'));
X=X/255;

%% Create the Gaussian kernel with a size of 9x9 and a center of 4
[P,center]=psfGauss([25,25],9);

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
MAXITER=500;
pars.MAXITER=2*MAXITER;
gamma=1e-4;

%% Find approximate optimal solution by ALM-1.5
[X_out,ALM15fun_all,ALM15time_all,totalsub_allALM15]=ALM(Bobs,P,center,wav,iwav,gamma,pars,1.5);
fval=ALM15fun_all(end);
pars.fval=fval;

%% Running algorithms 
pars.MAXITER=MAXITER;
[X_out,ALM15fun_all,ALM15time_all,totalsub_allALM15]=ALM(Bobs,P,center,wav,iwav,gamma,pars,1.5);
[X_out,IRAL11fun_all,IRAL11time_all,totalsub_allIRAL11]=IRAL(Bobs,P,center,wav,iwav,gamma,pars,1.1);
[X_out,IRAL3fun_all,IRAL3time_all,totalsub_allIRAL3]=IRAL(Bobs,P,center,wav,iwav,gamma,pars,3);
[X_ALM,ALM2fun_all,ALM2time_all,totalsub_allALM2]=ALM(Bobs,P,center,wav,iwav,gamma,pars,2);

%% Save the deblurred image
h = imshow(X_ALM,[]);
tests = getimage(h);
str=sprintf('img-ALM-2-size256.jpg');
imwrite(tests,str);
fprintf('Total sub\n');
fprintf('IRAL11: %d, IRAL3: %d, ALM15: %d, ALM2: %d',totalsub_allIRAL11(end),totalsub_allIRAL3(end),totalsub_allALM15(end),totalsub_allALM2(end));

%% Plotting fval
plot(ALM15time_all,log10(ALM15fun_all-fval),'-g','LineWidth',2);
hold on;
plot(ALM2time_all,log10(ALM2fun_all-fval),'-k','LineWidth',2);
hold on;
plot(IRAL11time_all,log10(IRAL11fun_all-fval),'-b','LineWidth',2);
hold on;
plot(IRAL3time_all,log10(IRAL3fun_all-fval),'-r','LineWidth',2);
hold off;
legend( 'ALM-1.5','ALM-2','IRAL-0.1','IRAL-2' )
ylabel('log10(fval)')
xlabel('time(s)')
%title('Function value over time - Cameraman');
ax3 = gca;
str3 = sprintf('Cameraman_fval.jpg');
exportgraphics(ax3,str3);

%% Plotting totalsub
plot(totalsub_allALM15,'-g','LineWidth',2);
hold on;
plot(totalsub_allALM2,'-k','LineWidth',2);
hold on;
plot(totalsub_allIRAL11,'-b','LineWidth',2);
hold on;
plot(totalsub_allIRAL3,'-r','LineWidth',2);
hold off;
legend( 'ALM-1.5','ALM-2','IRAL-0.1','IRAL-2' )
%ylabel('number')
xlabel('iteration')
%title('Total number of iterations in subproblems over time - Cameraman');
ax3 = gca;
str3 = sprintf('Cameraman_totalsub.jpg');
exportgraphics(ax3,str3);

