FROM golang:1.27

WORKDIR /go/src/app
COPY . .

RUN go get -v ./...
RUN go install -v ./...
RUN go build .

CMD ["rbac-check"]
