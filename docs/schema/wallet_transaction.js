import mongoose from 'mongoose';

const WalletTransactionSchema = new mongoose.Schema({
    UserObjectID: {
        type: mongoose.Schema.Types.ObjectId,
        ref: "User",
        required: true
    },
    Amount: {
        type: Number,
        required: true
    },
    TransactionType: {
        type: String,
        enum: ["Credit", "Debit"],
        required: true
    },
    TransactionDate: {
        type: Date,
        default: Date.now
    },
    Description: {
        type: String,
        default: ""
    },
    ReferenceID: {
        type: String,
        default: ""
    }
});

const WalletTransaction = mongoose.model("WalletTransaction", WalletTransactionSchema);

export default WalletTransaction; 