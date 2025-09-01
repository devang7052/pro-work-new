import mongoose from 'mongoose';

const WalletBalanceSchema = new mongoose.Schema({
    UserObjectID: {
        type: mongoose.Schema.Types.ObjectId,
        ref: "User",
        required: true,
        unique: true
    },
    TotalAmount: {
        type: Number,
        default: 0,
        required: true
    },
    LastUpdated: {
        type: Date,
        default: Date.now
    }
});

const WalletBalance = mongoose.model("WalletBalance", WalletBalanceSchema);

export default WalletBalance; 