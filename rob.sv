//this module is designed to implement re-order buffer function
//the input interface: data_in, seq, valid_in

//output interface: data_out, valid_out 

module rob#(
parameter DATA_WIDTH = 32,
parameter SEQ_WIDTH = 5,

)(
input logic clk,
input logic rst_n,
input logic [DATA_WIDTH-1:0] data_in,
input logic [SEQ_WIDTH-1:0] seq_in,
input logic valid_in,
output logic [DATA_WIDTH-1:0] data_out,
output logic valid_out

)

//this design is based on a buffer of size 2^SEQ_WIDTH, which can hold all the data and valid signal in flight
//the buffer is inilized with empty data and invalid signal
logic [DATA_WIDTH-1:0] buffer_data [0:(1<<SEQ_WIDTH)-1];
logic buffer_valid [0:(1<<SEQ_WIDTH)-1];

//the seq num is used as address to write the incoming data and valid signal into the buffer
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        //reset the buffer
        for (int i = 0; i < (1<<SEQ_WIDTH); i++) begin
            buffer_data[i] <= '0;
            buffer_valid[i] <= 1'b0;
        end
    end else if (valid_in) begin
        //write the incoming data and valid signal into the buffer
        buffer_data[seq_in] <= data_in;
        buffer_valid[seq_in] <= 1'b1;
    end

end

//the output data is determined by read pointer, which is initialized to 0 and increments by 1 when the output data is valid
logic [SEQ_WIDTH-1:0] read_ptr;
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        read_ptr <= '0;
    end else if (buffer_valid[read_ptr]) begin
        //output the data at the read pointer and set the valid signal to 1
        data_out <= buffer_data[read_ptr];
        valid_out <= 1'b1;

        //set the valid signal at the read pointer to 0 after outputting the data
        buffer_valid[read_ptr] <= 1'b0;  

        //increment the read pointer    
        read_ptr <= read_ptr + 1;

    end else begin
        //if the data at the read pointer is not valid, set the output valid signal to 0
        valid_out <= 1'b0;
    end
end

endmodule