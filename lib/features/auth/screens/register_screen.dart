import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  
  static const Map<String, List<String>> _stateDistricts = {
    'Andhra Pradesh': [
      'Alluri Sitharama Raju','Anakapalli','Ananthapuramu','Bapatla','Chittoor',
      'East Godavari','Eluru','Guntur','Kakinada','Konaseema','Krishna','Kurnool',
      'Manyam','Nandyal','Nellore','NTR','Palnadu','Prakasam','Sri Sathya Sai',
      'Srikakulam','Tirupati','Visakhapatnam','Vizianagaram','West Godavari','YSR Kadapa',
    ],
    'Arunachal Pradesh': [
      'Anjaw','Changlang','Dibang Valley','East Kameng','East Siang','Kamle',
      'Kra Daadi','Kurung Kumey','Lepa Rada','Lohit','Longding','Lower Dibang Valley',
      'Lower Siang','Lower Subansiri','Namsai','Pakke-Kessang','Papum Pare','Shi-Yomi',
      'Siang','Tawang','Tirap','Upper Dibang Valley','Upper Siang','Upper Subansiri',
      'West Kameng','West Siang',
    ],
    'Assam': [
      'Bajali','Baksa','Barpeta','Biswanath','Bongaigaon','Cachar','Charaideo',
      'Chirang','Darrang','Dhemaji','Dhubri','Dibrugarh','Dima Hasao','Goalpara',
      'Golaghat','Hailakandi','Hojai','Jorhat','Kamrup','Kamrup Metropolitan',
      'Karbi Anglong','Karimganj','Kokrajhar','Lakhimpur','Majuli','Morigaon',
      'Nagaon','Nalbari','Sivasagar','Sonitpur','South Salmara-Mankachar',
      'Tinsukia','Udalguri','West Karbi Anglong',
    ],
    'Bihar': [
      'Araria','Arwal','Aurangabad','Banka','Begusarai','Bhagalpur','Bhojpur',
      'Buxar','Darbhanga','East Champaran','Gaya','Gopalganj','Jamui','Jehanabad',
      'Kaimur','Katihar','Khagaria','Kishanganj','Lakhisarai','Madhepura',
      'Madhubani','Munger','Muzaffarpur','Nalanda','Nawada','Patna','Purnia',
      'Rohtas','Saharsa','Samastipur','Saran','Sheikhpura','Sheohar','Sitamarhi',
      'Siwan','Supaul','Vaishali','West Champaran',
    ],
    'Chhattisgarh': [
      'Balod','Baloda Bazar','Balrampur','Bastar','Bemetara','Bijapur','Bilaspur',
      'Dantewada','Dhamtari','Durg','Gariaband','Gaurela-Pendra-Marwahi',
      'Janjgir-Champa','Jashpur','Kabirdham','Kanker','Kondagaon','Korba',
      'Koriya','Khairagarh-Chhuikhadan-Gandai','Mahasamund',
      'Manendragarh-Chirmiri-Bharatpur','Mohla-Manpur-Ambagarh Chowki',
      'Mungeli','Narayanpur','Raigarh','Raipur','Rajnandgaon','Sakti',
      'Sarangarh-Bilaigarh','Sukma','Surajpur','Surguja',
    ],
    'Goa': ['North Goa','South Goa'],
    'Gujarat': [
      'Ahmedabad','Amreli','Anand','Aravalli','Banaskantha','Bharuch','Bhavnagar',
      'Botad','Chhota Udaipur','Dahod','Dang','Devbhoomi Dwarka','Gandhinagar',
      'Gir Somnath','Jamnagar','Junagadh','Kheda','Kutch','Mahisagar','Mehsana',
      'Morbi','Narmada','Navsari','Panchmahal','Patan','Porbandar','Rajkot',
      'Sabarkantha','Surat','Surendranagar','Tapi','Vadodara','Valsad',
    ],
    'Haryana': [
      'Ambala','Bhiwani','Charkhi Dadri','Faridabad','Fatehabad','Gurugram',
      'Hisar','Jhajjar','Jind','Kaithal','Karnal','Kurukshetra','Mahendragarh',
      'Nuh','Palwal','Panchkula','Panipat','Rewari','Rohtak','Sirsa','Sonipat',
      'Yamunanagar',
    ],
    'Himachal Pradesh': [
      'Bilaspur','Chamba','Hamirpur','Kangra','Kinnaur','Kullu',
      'Lahaul and Spiti','Mandi','Shimla','Sirmaur','Solan','Una',
    ],
    'Jharkhand': [
      'Bokaro','Chatra','Deoghar','Dhanbad','Dumka','East Singhbhum','Garhwa',
      'Giridih','Godda','Gumla','Hazaribagh','Jamtara','Khunti','Koderma',
      'Latehar','Lohardaga','Pakur','Palamu','Ramgarh','Ranchi','Sahebganj',
      'Seraikela Kharsawan','Simdega','West Singhbhum',
    ],
    'Karnataka': [
      'Bagalkote','Ballari','Belagavi','Bengaluru Rural','Bengaluru Urban',
      'Bidar','Chamarajanagar','Chikkaballapura','Chikkamagaluru','Chitradurga',
      'Dakshina Kannada','Davanagere','Dharwad','Gadag','Hassan','Haveri',
      'Kalaburagi','Kodagu','Kolar','Koppal','Mandya','Mysuru','Raichur',
      'Ramanagara','Shivamogga','Tumakuru','Udupi','Uttara Kannada',
      'Vijayapura','Vijayanagara','Yadgir',
    ],
    'Kerala': [
      'Alappuzha','Ernakulam','Idukki','Kannur','Kasaragod','Kollam',
      'Kottayam','Kozhikode','Malappuram','Palakkad','Pathanamthitta',
      'Thiruvananthapuram','Thrissur','Wayanad',
    ],
    'Madhya Pradesh': [
      'Agar Malwa','Alirajpur','Anuppur','Ashoknagar','Balaghat','Barwani',
      'Betul','Bhind','Bhopal','Burhanpur','Chhatarpur','Chhindwara','Damoh',
      'Datia','Dewas','Dhar','Dindori','Guna','Gwalior','Harda','Indore',
      'Jabalpur','Jhabua','Katni','Khandwa','Khargone','Maihar','Mandla',
      'Mandsaur','Mauganj','Morena','Narmadapuram','Narsinghpur','Neemuch',
      'Niwari','Panna','Raisen','Rajgarh','Ratlam','Rewa','Sagar','Satna',
      'Sehore','Seoni','Shahdol','Shajapur','Sheopur','Shivpuri','Sidhi',
      'Singrauli','Tikamgarh','Ujjain','Umaria','Vidisha',
    ],
    'Maharashtra': [
      'Ahmednagar','Akola','Amravati','Aurangabad','Beed','Bhandara','Buldhana',
      'Chandrapur','Dhule','Gadchiroli','Gondia','Hingoli','Jalgaon','Jalna',
      'Kolhapur','Latur','Mumbai City','Mumbai Suburban','Nagpur','Nanded',
      'Nandurbar','Nashik','Osmanabad','Palghar','Parbhani','Pune','Raigad',
      'Ratnagiri','Sangli','Satara','Sindhudurg','Solapur','Thane','Wardha',
      'Washim','Yavatmal',
    ],
    'Manipur': [
      'Bishnupur','Chandel','Churachandpur','Imphal East','Imphal West',
      'Jiribam','Kakching','Kamjong','Kangpokpi','Noney','Pherzawl',
      'Senapati','Tamenglong','Tengnoupal','Thoubal','Ukhrul',
    ],
    'Meghalaya': [
      'East Garo Hills','East Jaintia Hills','East Khasi Hills',
      'Eastern West Khasi Hills','North Garo Hills','Ri Bhoi','South Garo Hills',
      'South West Garo Hills','South West Khasi Hills','West Garo Hills',
      'West Jaintia Hills','West Khasi Hills',
    ],
    'Mizoram': [
      'Aizawl','Champhai','Hnahthial','Khawzawl','Kolasib','Lawngtlai',
      'Lunglei','Mamit','Saitual','Serchhip','Siaha',
    ],
    'Nagaland': [
      'Chumoukedima','Dimapur','Kiphire','Kohima','Longleng','Mokokchung',
      'Mon','Niuland','Noklak','Peren','Phek','Shamator','Tseminyu',
      'Tuensang','Wokha','Zunheboto',
    ],
    'Odisha': [
      'Angul','Balangir','Balasore','Bargarh','Bhadrak','Boudh','Cuttack',
      'Deogarh','Dhenkanal','Gajapati','Ganjam','Jagatsinghpur','Jajpur',
      'Jharsuguda','Kalahandi','Kandhamal','Kendrapara','Kendujhar','Khordha',
      'Koraput','Malkangiri','Mayurbhanj','Nabarangpur','Nayagarh','Nuapada',
      'Puri','Rayagada','Sambalpur','Subarnapur','Sundergarh',
    ],
    'Punjab': [
      'Amritsar','Barnala','Bathinda','Faridkot','Fatehgarh Sahib','Fazilka',
      'Ferozepur','Gurdaspur','Hoshiarpur','Jalandhar','Kapurthala','Ludhiana',
      'Malerkotla','Mansa','Moga','Mohali','Muktsar','Pathankot','Patiala',
      'Ropar','Sangrur','Nawanshahr','Tarn Taran',
    ],
    'Rajasthan': [
      'Ajmer','Alwar','Banswara','Baran','Barmer','Bharatpur','Bhilwara',
      'Bikaner','Bundi','Chittorgarh','Churu','Dausa','Dholpur','Dungarpur',
      'Ganganagar','Hanumangarh','Jaipur','Jaisalmer','Jalore','Jhalawar',
      'Jhunjhunu','Jodhpur','Karauli','Kota','Nagaur','Pali','Pratapgarh',
      'Rajsamand','Sawai Madhopur','Sikar','Sirohi','Tonk','Udaipur',
    ],
    'Sikkim': [
      'East Sikkim','North Sikkim','Pakyong','Soreng','South Sikkim','West Sikkim',
    ],
    'Tamil Nadu': [
      'Ariyalur','Chengalpattu','Chennai','Coimbatore','Cuddalore','Dharmapuri',
      'Dindigul','Erode','Kallakurichi','Kancheepuram','Kanyakumari','Karur',
      'Krishnagiri','Madurai','Mayiladuthurai','Nagapattinam','Namakkal',
      'Nilgiris','Perambalur','Pudukkottai','Ramanathapuram','Ranipet','Salem',
      'Sivaganga','Tenkasi','Thanjavur','Theni','Thoothukudi','Tiruchirappalli',
      'Tirunelveli','Tirupathur','Tiruppur','Tiruvallur','Tiruvannamalai',
      'Tiruvarur','Vellore','Viluppuram','Virudhunagar',
    ],
    'Telangana': [
      'Adilabad','Bhadradri Kothagudem','Hanumakonda','Hyderabad','Jagtial',
      'Jangaon','Jayashankar Bhupalpally','Jogulamba Gadwal','Kamareddy',
      'Karimnagar','Khammam','Komaram Bheem','Mahabubabad','Mahabubnagar',
      'Mancherial','Medak','Medchal-Malkajgiri','Mulugu','Nagarkurnool',
      'Nalgonda','Narayanpet','Nirmal','Nizamabad','Peddapalli',
      'Rajanna Sircilla','Rangareddy','Sangareddy','Siddipet','Suryapet',
      'Vikarabad','Wanaparthy','Warangal','Yadadri Bhuvanagiri',
    ],
    'Tripura': [
      'Dhalai','Gomati','Khowai','North Tripura','Sepahijala',
      'South Tripura','Unakoti','West Tripura',
    ],
    'Uttar Pradesh': [
      'Agra','Aligarh','Ambedkar Nagar','Amethi','Amroha','Auraiya','Ayodhya',
      'Azamgarh','Baghpat','Bahraich','Ballia','Balrampur','Banda','Barabanki',
      'Bareilly','Basti','Bhadohi','Bijnor','Budaun','Bulandshahr','Chandauli',
      'Chitrakoot','Deoria','Etah','Etawah','Farrukhabad','Fatehpur','Firozabad',
      'Gautam Buddh Nagar','Ghaziabad','Ghazipur','Gonda','Gorakhpur','Hamirpur',
      'Hapur','Hardoi','Hathras','Jalaun','Jaunpur','Jhansi','Kannauj',
      'Kanpur Dehat','Kanpur Nagar','Kasganj','Kaushambi','Kushinagar',
      'Lakhimpur Kheri','Lalitpur','Lucknow','Maharajganj','Mahoba','Mainpuri',
      'Mathura','Mau','Meerut','Mirzapur','Moradabad','Muzaffarnagar','Pilibhit',
      'Pratapgarh','Prayagraj','Raebareli','Rampur','Saharanpur','Sambhal',
      'Sant Kabir Nagar','Shahjahanpur','Shamli','Shrawasti','Siddharthnagar',
      'Sitapur','Sonbhadra','Sultanpur','Unnao','Varanasi',
    ],
    'Uttarakhand': [
      'Almora','Bageshwar','Chamoli','Champawat','Dehradun','Haridwar',
      'Nainital','Pauri Garhwal','Pithoragarh','Rudraprayag','Tehri Garhwal',
      'Udham Singh Nagar','Uttarkashi',
    ],
    'West Bengal': [
      'Alipurduar','Bankura','Birbhum','Cooch Behar','Dakshin Dinajpur',
      'Darjeeling','Hooghly','Howrah','Jalpaiguri','Jhargram','Kalimpong',
      'Kolkata','Malda','Murshidabad','Nadia','North 24 Parganas',
      'Paschim Bardhaman','Paschim Medinipur','Purba Bardhaman','Purba Medinipur',
      'Purulia','South 24 Parganas','Uttar Dinajpur',
    ],
    'Andaman & Nicobar': [
      'Nicobar','North and Middle Andaman','South Andaman',
    ],
    'Chandigarh': ['Chandigarh'],
    'Dadra & Nagar Haveli and Daman & Diu': ['Dadra & Nagar Haveli','Daman','Diu'],
    'Delhi': [
      'Central Delhi','East Delhi','New Delhi','North Delhi','North East Delhi',
      'North West Delhi','Shahdara','South Delhi','South East Delhi',
      'South West Delhi','West Delhi',
    ],
    'Jammu & Kashmir': [
      'Anantnag','Bandipora','Baramulla','Budgam','Doda','Ganderbal','Jammu',
      'Kathua','Kishtwar','Kulgam','Kupwara','Poonch','Pulwama','Rajouri',
      'Ramban','Reasi','Samba','Shopian','Srinagar','Udhampur',
    ],
    'Ladakh': ['Kargil','Leh'],
    'Lakshadweep': ['Lakshadweep'],
    'Puducherry': ['Karaikal','Mahe','Puducherry','Yanam'],
  };

  String? _selectedState;
  String? _selectedDistrict;
  String _selectedRole = 'User';
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _villageCtrl.dispose();
    super.dispose();
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedState == null || _selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select State and District'), backgroundColor: AppColors.warning));
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_phone', _phoneCtrl.text.trim());
      await prefs.setString('user_password', _passwordCtrl.text);
      await prefs.setString('user_role', _selectedRole);
      await prefs.setString('user_name', _nameCtrl.text.trim());
      await prefs.setString('user_state', _selectedState!);
      await prefs.setString('user_district', _selectedDistrict!);
      
      await Future.delayed(const Duration(seconds: 1)); 
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration Successful! Please login.'), backgroundColor: AppColors.success)
        );
        context.go('/login');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger)
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                right: 0,
                child: GlowOrb(alignment: Alignment.topRight, size: 200),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: AppRadius.mediumBR,
                      ),
                      child: const Text('🌾', style: TextStyle(fontSize: 28)),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create Account',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          'Join thousands of smart farmers',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['User', 'Vendor', 'Govt. Sales'].map((role) {
                      final isSel = _selectedRole == role;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedRole = role),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSel ? AppColors.primary : AppColors.glassWhite,
                              borderRadius: AppRadius.chipBR,
                              border: Border.all(color: isSel ? AppColors.primary : AppColors.glassBorder),
                            ),
                            child: Text(
                              role == 'User' ? 'Farmer (User)' : role,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: isSel ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _field(
                          controller: _nameCtrl,
                          label: 'Full Name',
                          icon: Icons.person_rounded,
                          hint: 'Enter your full name',
                          validator: (v) => v!.isEmpty ? 'Name is required' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _field(
                          controller: _phoneCtrl,
                          label: 'Phone Number',
                          icon: Icons.phone_android_rounded,
                          hint: '+91 XXXXX XXXXX',
                          keyboardType: TextInputType.phone,
                          validator: (v) => v!.length < 10 ? 'Enter valid phone number' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _field(
                          controller: _passwordCtrl,
                          label: 'Password',
                          icon: Icons.lock_rounded,
                          hint: 'Create a strong password',
                          isPassword: true,
                          validator: (v) => v!.length < 6 ? 'Password must be at least 6 chars' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _field(
                          controller: _confirmPasswordCtrl,
                          label: 'Confirm Password',
                          icon: Icons.lock_clock_rounded,
                          hint: 'Re-enter password',
                          isPassword: true,
                          validator: (v) => v != _passwordCtrl.text ? 'Passwords do not match' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _field(
                          controller: _villageCtrl,
                          label: 'Village / Town',
                          icon: Icons.location_city_rounded,
                          hint: 'Your village or town name',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedState,
                                  isExpanded: true,
                                  hint: Text('State', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Nunito', fontSize: 13)),
                                  decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.account_balance_rounded, color: AppColors.primary, size: 20),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                                  ),
                                  dropdownColor: const Color(0xFF0B1B0E),
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito', fontSize: 13),
                                  items: _stateDistricts.keys.map<DropdownMenuItem<String>>((String s) => DropdownMenuItem<String>(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                                  onChanged: (val) {
                                  setState(() {
                                    _selectedState = val;
                                    _selectedDistrict = null; 
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedDistrict,
                                  isExpanded: true,
                                  hint: Text('District', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Nunito', fontSize: 13)),
                                  decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.map_rounded, color: AppColors.primary, size: 20),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                                  ),
                                  dropdownColor: const Color(0xFF0B1B0E),
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito', fontSize: 13),
                                  items: (_selectedState != null ? _stateDistricts[_selectedState]! : <String>[]).map<DropdownMenuItem<String>>((String d) => DropdownMenuItem<String>(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                                  onChanged: (val) {
                                  setState(() => _selectedDistrict = val);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AnimatedGlassButton(
                          label: 'Register & Get Started',
                          icon: Icons.agriculture_rounded,
                          isLoading: _isLoading,
                          onPressed: _register,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already registered? ',
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Nunito'),
                            ),
                            GestureDetector(
                              onTap: () => context.go('/login'),
                              child: const Text(
                                'Sign In',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      obscureText: isPassword && _obscurePassword,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
      ),
    );
  }
}
