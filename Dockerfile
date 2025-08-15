FROM mongo:8.0.13
COPY ./tls /tls
RUN mkdir shellscripts
COPY ./shellscripts /shellscripts
RUN chmod -R +x /shellscripts
