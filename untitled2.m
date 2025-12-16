%% Load the image
clc; 
X=double(imread('cameraman.pgm'));
X=X/255;
h = imshow(X,[]);
v = getimage(h);
str=sprintf('img-original.jpg');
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
MAXITER=500;
pars.MAXITER=2*MAXITER;
gamma=1e-4;
%[X_out,fun_allss]=deblur_wavelet_PGM(Bobs,P,center,wav,iwav,gamma,pars)
%% Find approximate optimal solution by ALM-1.5
[X_ALM15,ALM15fun_all,ALM15time_all,totalsub_allALM15]=ALM(Bobs,P,center,wav,iwav,gamma,pars,1.5);
fval=ALM15fun_all(end);
h = imshow(X_ALM15,[]);
v = getimage(h);
str=sprintf('img-deblurred-ALM-15-256-%d.jpg',length(ALM15fun_all));
imwrite(v,str);
pars.fval=fval;

%% Running algorithms 
pars.MAXITER=MAXITER;
[X_ALM15,ALM15fun_all,ALM15time_all,totalsub_allALM15]=ALM(Bobs,P,center,wav,iwav,gamma,pars,1.5);
[X_out,IGAL11fun_all,IGAL11time_all,totalsub_allIGAL11]=IGAL(Bobs,P,center,wav,iwav,gamma,pars,1.1);
[X_out,IGAL3fun_all,IGAL3time_all,totalsub_allIGAL3]=IGAL(Bobs,P,center,wav,iwav,gamma,pars,3);
[X_ALM,ALM2fun_all,ALM2time_all,totalsub_allALM2]=ALM(Bobs,P,center,wav,iwav,gamma,pars,2);

%% Save the deblurred image

imwrite(v,str);
fprintf('Total sub\n');
fprintf('IGAL11: %d, IGAL3: %d, ALM15: %d, ALM2: %d',totalsub_allIGAL11(end),totalsub_allIGAL3(end),totalsub_allALM15(end),totalsub_allALM2(end));

%% Plotting fval
plot(ALM15time_all,log10(ALM15fun_all-fval),'-g','LineWidth',2);
hold on;
plot(ALM2time_all,log10(ALM2fun_all-fval),'-k','LineWidth',2);
hold on;
plot(IGAL11time_all,log10(IGAL11fun_all-fval),'-b','LineWidth',2);
hold on;
plot(IGAL3time_all,log10(IGAL3fun_all-fval),'-r','LineWidth',2);
hold off;
legend( 'ALM-1.5','ALM-2','IGAL-0.1','IGAL-2' )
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
plot(totalsub_allIGAL11,'-b','LineWidth',2);
hold on;
plot(totalsub_allIGAL3,'-r','LineWidth',2);
hold off;
legend( 'ALM-1.5','ALM-2','IGAL-0.1','IGAL-2' )
%ylabel('number')
xlabel('iteration')
%title('Total number of iterations in subproblems over time - Cameraman');
ax3 = gca;
str3 = sprintf('Cameraman_totalsub.jpg');
exportgraphics(ax3,str3);

%% Save file
    strfile=sprintf('Result-Cameraman.txt');
    fileID=fopen(strfile,'w');
    fprintf(fileID,'fval=%g\n',fval);
    fprintf(fileID,'#-------------ALM2---------------------\n');
    fprintf(fileID,'ALM2fun_all=[');
    fprintf(fileID,'%g;',ALM2fun_all);
    fprintf(fileID,']\n');
    fprintf(fileID,'timeALM2=[');
    fprintf(fileID,'%g;',ALM2time_all);  
    fprintf(fileID,']\n');
    fprintf(fileID,'totalsub_allALM2=[');
    fprintf(fileID,'%g;',totalsub_allALM2);  
    fprintf(fileID,']\n');
    

    fprintf(fileID,'#-------------ALM15---------------------\n');
    fprintf(fileID,'ALM15fun_all=[');
    fprintf(fileID,'%g;',ALM15fun_all);
    fprintf(fileID,']\n');
    fprintf(fileID,'timeALM15=[');
    fprintf(fileID,'%g;',ALM15time_all);  
    fprintf(fileID,']\n');
    fprintf(fileID,'totalsub_allALM15=[');
    fprintf(fileID,'%g;',totalsub_allALM15);  
    fprintf(fileID,']\n');
    
    fprintf(fileID,'#-------------IGAL11---------------------\n');
    fprintf(fileID,'IGAL11fun_all=[');
    fprintf(fileID,'%g;',IGAL11fun_all);
    fprintf(fileID,']\n');
    fprintf(fileID,'timeIGAL11=[');
    fprintf(fileID,'%g;',IGAL11time_all);  
    fprintf(fileID,']\n');
    fprintf(fileID,'totalsub_allIGAL11=[');
    fprintf(fileID,'%g;',totalsub_allIGAL11);  
    fprintf(fileID,']\n');
    
    fprintf(fileID,'#-------------IGAL3---------------------\n');
    fprintf(fileID,'IGAL3fun_all=[');
    fprintf(fileID,'%g;',IGAL3fun_all);
    fprintf(fileID,']\n');
    fprintf(fileID,'timeIGAL3=[');
    fprintf(fileID,'%g;',IGAL3time_all);  
    fprintf(fileID,']\n');
    fprintf(fileID,'totalsub_allIGAL3=[');
    fprintf(fileID,'%g;',totalsub_allIGAL3);  
    fprintf(fileID,']\n');
