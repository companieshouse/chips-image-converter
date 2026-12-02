FROM 300288021642.dkr.ecr.eu-west-2.amazonaws.com/ch-oraclelinux:2.0.1
# trigger fir check on migration
ENV ORACLE_HOME=/apps/oracle

RUN yum -y update-minimal --security && \
    yum -y --enablerepo=ol8_codeready_builder install libtiff-tools && \
    yum -y install poppler-utils && \
    yum -y install vim && \
    yum -y install gcc && \
    yum -y install make && \
    yum clean all && \
    rm -rf /var/cache/yum

RUN mkdir -p /apps && \
    chmod a+xr /apps && \
    useradd -d ${ORACLE_HOME} -m -s /bin/bash weblogic

USER weblogic

 # Copy all batch jobs to ORACLE_HOME
 # Download gs
COPY --chown=weblogic image-converters ${ORACLE_HOME}/

RUN cd ${ORACLE_HOME} && mkdir ghostscript && mkdir EFAttachments && cd ghostscript && \
    chmod a+xr ${ORACLE_HOME}/*.sh && \
    curl -L https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10080/ghostpdl-10.08.0.tar.gz -o gs.tgz && \
    tar -xvzf *.tgz && rm *.tgz

USER root

# Build & install ghostscript
RUN cd ${ORACLE_HOME}/ghostscript/ghostpdl-10.08.0 && \
    ./configure && \
    make install

USER weblogic

RUN bash
