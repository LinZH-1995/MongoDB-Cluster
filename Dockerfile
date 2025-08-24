FROM mongo:8.0.13
RUN mkdir shellscripts
COPY --chmod=755 ./shellscripts /shellscripts
