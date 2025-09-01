import mongoose from 'mongoose';

const OffersSchema = new mongoose.Schema({
    heading:{
        type: String,
        required: true,
    },
    subheading:{
        type: String,
        required: true,
    },
    
    details:{
        type: String,
        required: false,
    },
    
    CouponCode:{
        type: String,
        required: true,
    },
});

const Offers = mongoose.model("Offers", OffersSchema);

export default Offers