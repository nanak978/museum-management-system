function requireLogin(req,res,next){if(!req.session.user)return res.status(401).json({error:'Please log in.'});next();}
function requireRole(...roles){return (req,res,next)=>{if(!req.session.user||!roles.includes(req.session.user.role))return res.status(403).json({error:'You do not have permission for this action.'});next();};}
module.exports={requireLogin,requireRole};
