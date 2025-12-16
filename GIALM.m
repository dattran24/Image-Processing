function [X_out,fun_all,time_all,totalsub_all]=GIALM(Bobs,P,center,W,WT,gamma,pars,constant)
tic
flag=exist('pars');
lambda=5;
if (flag&isfield(pars,'MAXITER'))
    MAXITER=pars.MAXITER;
else
    MAXITER=100;
end
if(flag&isfield(pars,'fig'))
    fig=pars.fig;
else
    fig=1;
end
if (flag&isfield(pars,'BC'))
    BC=pars.BC;
else
    BC='reflexive';
end
if (flag&isfield(pars,'tv'))
    tv=pars.tv;
else
    tv='iso';
end

% If there are two output arguments, initalize the function values vector.
if (nargout==4)
    fun_all=[];
    time_all=[];
    totalsub_all=[];
end

[m,n]=size(Bobs);
Pbig=padPSF(P,[m,n]);

switch BC
    case 'reflexive'
        trans=@(X)dct2(X);
        itrans=@(X)idct2(X);
        % computng the eigenvalues of the blurring matrix         
        e1=zeros(m,n);
        e1(1,1)=1;
        Sbig=dct2(dctshift(Pbig,center))./dct2(e1);
    case 'periodic'
        trans=@(X) 1/sqrt(m*n)*fft2(X);
        itrans=@(X) sqrt(m*n)*ifft2(X);
        % computng the eigenvalues of the blurring matrix         
        Sbig=fft2(circshift(Pbig,1-center));
    otherwise
        error('Invalid boundary conditions should be reflexive or periodic');
end
% computing the two dimensional transform of Bobs
Btrans=trans(Bobs);
ATB=itrans(Sbig.*Btrans);
norm(ATB,inf)
%The Lipschitz constant of the gradient of subprblem
L=1+lambda*max(max(abs(Sbig).^2));
% Parameter setting
eps=1;
theta=0.8;
% initialization
X_iter=Bobs;
Y_iter=zeros(m,n);
fprintf('************\n');
fprintf('**GIALM-%.2f**\n',constant);
fprintf('************\n');
fprintf('#iter      fun-val           relative-dif           eps\n==============================\n');
k=1;
mapA=@(X)itrans(Sbig.*trans(X));
mapAT=@(X)itrans(Sbig.*trans(X));
t=sum(sum(abs(W(X_iter))));
fun_val=0.5*norm(Sbig.*trans(X_iter)-Btrans,'fro')^2+gamma*t;
fun_all=[fun_all;fun_val];
time_all=[time_all;toc];
fprintf('%3d    %15.5f \n',0,fun_val);
function g=grad(y,lambda,lamgam,x)
    g=y-mapA(prox(lamgam,x-lambda*(mapAT(y)-ATB)));
end
function y=sub_grad(lambda,L,gamma,x,y_init,error)
    y=y_init;
    lamgam=lambda*gamma;
    while norm(grad(y,lambda,lamgam,x))>error
        y=y-(1/L)*grad(y,lambda,lamgam,x);
        totalsub=totalsub+1;
    end
end
count=0;
totalsub=0;
for i=1:MAXITER
    if (flag&isfield(pars,'fval'))
        if fun_val<=pars.fval
            break
        end
    end
    if (flag&isfield(pars,'time'))
        if toc>pars.time
            break
        end
    end
    % Store the old value of the iterate and the t-constant
    X_old=X_iter;
    Y_iter=sub_grad(lambda,L,gamma,X_iter,Y_iter,sqrt(lambda)*eps);
    % Find AT(y-b)
    ATY=mapAT(Y_iter);
    Z_iter=projection(gamma,(X_iter/lambda)-ATY+ATB);
    g=ATB-Z_iter-ATY;
    while norm(vecnorm(g))<=constant*eps
        eps=theta*eps;
        Y_iter=sub_grad(lambda,L,gamma,X_iter,Y_iter,sqrt(lambda)*eps);
        Z_iter=projection(gamma,(X_iter/lambda)-ATY+ATB);
        g=ATB-Z_iter-ATY;
    end
    X_iter=X_iter+lambda*g;
    % Compute the l1 norm of the wavelet transform and the function value and store it in
    % the function values vector fun_all if exists.
    t=sum(sum(abs(W(X_iter))));
    fun_val=0.5*norm(Sbig.*trans(X_iter)-Btrans,'fro')^2+gamma*t;
    if (nargout==4)
        fun_all=[fun_all;fun_val];
        time_all=[time_all;toc];
        totalsub_all=[totalsub_all;totalsub];
    end
    % printing the information of the current iteration
    fprintf('%3d    %15.5f                %15.5f              %.2e \n',i,fun_val,norm(X_iter-X_old,'fro')/norm(X_old,'fro'),sqrt(lambda)*eps);

    if (fig)
        figure(314)
        imshow(X_iter,[])
    end
    if (flag&isfield(pars,'showtime'))
        if toc>pars.showtime && count==0
            count=1;
            h = imshow(X_iter,[]);
            test = getimage(h);
            str=sprintf('GIALM-%.1f-size %d-iter %d.tif',constant,m,i);
            imwrite(test,str);
        end
    end 
    k=k+1;
end
X_out=X_iter;
toc
end