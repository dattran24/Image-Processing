function z = prox(lamgam,x)
    z =sign(x).*max(abs(x)-lamgam,0);
end