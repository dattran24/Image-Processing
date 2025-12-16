function [X_out,fun_all]=ACIRAL(Bobs,P,center,W,WT,lambda,pars)
tic
flag=exist('pars');
llambda=4;
ggamma=lambda;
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
if (nargout==2)
    fun_all=[];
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
%The Lipschitz constant of the gradient of subprblem
L=1+llambda*max(max(abs(Sbig).^2));
% Parameter setting
eps=1;
theta=0.5;


% initialization
X_iter=Bobs;
Y_iter=zeros(m,n);
WW=Y_iter;
t_new=1;
fprintf('************\n');
fprintf('**IRAL**\n');
fprintf('************\n');
fprintf('#iter      fun-val           relative-dif           eps\n==============================\n');
k=1;
mapA=@(X)itrans(Sbig.*trans(X));
mapAT=@(X)itrans(Sbig.*trans(X));
function g=grad(y,llambda,lamgam,x)
    g=y-mapA(prox(lamgam,x-llambda*(mapAT(y)-ATB)));
end
function y=sub_grad(llambda,L,ggamma,x,y_init,error)
    y=y_init;
    lamgam=llambda*ggamma;
    while norm(grad(y,llambda,lamgam,x))>error
        y=y-(1/L)*grad(y,llambda,lamgam,x);
    end
end

for i=1:MAXITER
    % Store the old value of the iterate and the t-constant
    X_old=X_iter;
    Y_old=Y_iter;
    t_old=t_new;
    % New dual step
    Y_iter=sub_grad(llambda,L,ggamma,X_iter,WW,sqrt(llambda)*eps);
    % Acceleration
    t_new=(1+sqrt(1+4*t_old^2))/2;
    WW=Y_iter+(t_old-1)/t_new*(Y_iter-Y_old);
    % Find AT(y-b)
    ATY=mapAT(Y_iter);  
    Z_iter=projection(ggamma,(X_iter/llambda)-ATY+ATB);
    g=ATB-Z_iter-ATY;
    if norm(g)<=2*eps
        eps=theta*eps;
    else
        %X_iter=X_iter-llambda*(ATY+Z_iter-ATB);
        X_iter=X_iter+llambda*g;
    end
    % Compute the l1 norm of the wavelet transform and the function value and store it in
    % the function values vector fun_all if exists.
    t=sum(sum(abs(W(X_iter))));
    fun_val=0.5*norm(Sbig.*trans(X_iter)-Btrans,'fro')^2+ggamma*t;
    if (nargout==2)
        fun_all=[fun_all;fun_val];
    end
    % printing the information of the current iteration
    fprintf('%3d    %15.5f                %15.5f              %.2e \n',i,fun_val,norm(X_iter-X_old,'fro')/norm(X_old,'fro'),eps);
    
    if (fig)
        figure(314)
        imshow(X_iter,[])
    end
    k=k+1;
end

X_out=X_iter;
toc
end