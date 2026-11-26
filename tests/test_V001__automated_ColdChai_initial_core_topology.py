          content:
            application/json:
              schema:
                $ref: "#/components/schemas/FloorChargingPadResponse"
    post:
      operationId: "ingestFloorChargingPadFrame"
      summary: "Ingest high-rate sensor frame for FloorChargingPad"
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: "#/components/schemas/FloorChargingPadFrameRequest"
      responses:
        "202":
